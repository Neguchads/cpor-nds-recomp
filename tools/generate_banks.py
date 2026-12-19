#!/usr/bin/env python3
"""Generate private title banks from a user-supplied ACBE ROM."""
import argparse
import hashlib
import struct
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ROM_SHA256 = '1174a36fd91f79e95e90b76aa1268af8fc09f69c04cc8e5b4ff791e872254abd'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--rom', type=Path, required=True)
    parser.add_argument('--compiler', type=Path, required=True, help='nds_recompile executable')
    parser.add_argument('--out', type=Path, required=True, help='new, empty output directory')
    args = parser.parse_args()
    data = args.rom.read_bytes()
    if len(data) != 0x4000000 or data[12:16] != b'ACBE' or hashlib.sha256(data).hexdigest() != ROM_SHA256:
        parser.error('Expected the exact USA ACBE revision 0 ROM')
    if args.out.exists() and any(args.out.iterdir()):
        parser.error('Output directory must be empty')
    args.out.mkdir(parents=True, exist_ok=True)
    inputs = args.out / 'inputs'
    banks = args.out / 'banks'
    inputs.mkdir()
    banks.mkdir()
    u32 = lambda offset: struct.unpack_from('<I', data, offset)[0]

    def emit(name, offset, size, config, shards):
        if offset + size > len(data):
            raise ValueError('Image range outside ROM')
        image = inputs / (name + '.bin')
        image.write_bytes(data[offset:offset + size])
        subprocess.run([str(args.compiler.resolve()), '--config', str(config), '--bin', str(image),
                        '--out', str(banks), '--bank', name, '--validate-live-bytes',
                        '--shards', str(shards)], check=True)

    emit('por_arm7', u32(0x30), u32(0x3c), ROOT / 'config/por_arm7.toml', 2)
    emit('por_arm9', u32(0x20), u32(0x2c), ROOT / 'config/por_arm9.toml', 4)
    y9, y9_size, fat = u32(0x50), u32(0x54), u32(0x48)
    if y9_size % 32:
        raise ValueError('Invalid overlay table')
    overlays = {}
    for pos in range(y9, y9 + y9_size, 32):
        overlay_id, address, size, _, _, _, file_id, _ = struct.unpack_from('<8I', data, pos)
        overlays[overlay_id] = (address, size, file_id)
    for overlay_id in range(26, 40):
        address, size, file_id = overlays[overlay_id]
        start, end = struct.unpack_from('<II', data, fat + file_id * 8)
        if address != 0x022E01A0 or end - start != size:
            raise ValueError('Unexpected overlay layout')
        name = f'por_arm9_overlay_{overlay_id:03d}_{address:08X}'
        emit(name, start, size, ROOT / 'config' / (name + '.toml'), 2)
    print('Private banks generated in', banks)


if __name__ == '__main__':
    main()
