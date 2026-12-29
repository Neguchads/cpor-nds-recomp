#!/usr/bin/env python3
"""Check the contents and metadata of a CPOR release package."""
import argparse
import ast
import json
from pathlib import Path
import re
import tomllib

FILES = {
    'CPOR.exe', 'README.md', 'ROADMAP.md', 'CONTRIBUTING.md', 'CHANGELOG.md', 'NOTICE.md',
    'licenses/ndsrecomp-LICENSE.txt', 'licenses/GPL-3.0.txt', 'licenses/libslirp-COPYRIGHT.txt',
    'game.toml', 'recomplauncher.json', 'assets/hero.svg', 'docs/SETUP.md',
    'patches/ndsrecomp-msvc.patch', 'patches/ndsrecomp-windows.patch', 'patches/ndsrecomp-cpor-ui.patch', 'tools/Bootstrap.cs', 'tools/Session.ps1', 'docs/RELEASE_SECURITY_GATE.md',
    'tools/generate_banks.py', 'tools/verify_package.py', 'tools/Package.ps1',
    'config/por_arm7.toml', 'config/por_arm9.toml',
}
FILES.update(f'config/por_arm9_overlay_{i:03d}_022E01A0.toml' for i in range(26, 40))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('package', type=Path)
    root = parser.parse_args().package
    actual = {p.relative_to(root).as_posix() for p in root.rglob('*') if p.is_file()}
    if actual != FILES:
        raise SystemExit(f'Unexpected or missing files: {sorted(actual ^ FILES)}')
    bootstrap = (root / 'CPOR.exe').read_bytes()
    if bootstrap[:2] != b'MZ':
        raise SystemExit('Invalid Windows bootstrap')
    bootstrap_source = (root / 'tools/Bootstrap.cs').read_text(encoding='utf-8-sig')
    if re.search(r'-ExecutionPolicy\s+(?:Bypass|Unrestricted)', bootstrap_source, re.IGNORECASE):
        raise SystemExit('Bootstrap must not override the user PowerShell execution policy')
    bootstrap_strings = bootstrap.decode('utf-16le', errors='ignore')
    if re.search(r'ExecutionPolicy\s+(?:Bypass|Unrestricted)', bootstrap_strings, re.IGNORECASE):
        raise SystemExit('Compiled bootstrap overrides the user PowerShell execution policy')
    for name in sorted(FILES - {'CPOR.exe'}):
        text = (root / name).read_text(encoding='utf-8-sig')
        if re.search(r'(?<![A-Za-z])[A-Za-z]:[/\\]|gh[pousr]_[A-Za-z0-9]{20}|BEGIN [A-Z ]*PRIVATE KEY', text):
            raise SystemExit(f'Local path or credential pattern in {name}')
        if name.endswith('.py'):
            ast.parse(text, filename=name)
        if name.startswith('config/'):
            config = tomllib.loads(text)
            if set(config) != {'program', 'identity', 'entry_point'}:
                raise SystemExit(f'Unexpected config fields in {name}')
            if any(set(row) - {'addr', 'mode', 'name'} for row in config['entry_point']):
                raise SystemExit(f'Unexpected entry fields in {name}')
    manifest = json.loads((root / 'recomplauncher.json').read_text(encoding='utf-8-sig'))
    if manifest['start']['program'] != ['CPOR.exe'] or manifest['prepare']['program'] != ['CPOR.exe']:
        raise SystemExit('Unexpected launcher program')
    for dump in manifest['inputs'][0]['dumps']:
        if not re.fullmatch(r'[0-9a-fA-F]{8}', dump.get('crc32', '')):
            raise SystemExit('Invalid dump CRC32')
    print(f'Package verified: {len(FILES)} files')


if __name__ == '__main__':
    main()
