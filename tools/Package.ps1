param(
    [ValidatePattern('^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?$')]
    [string]$Version = '0.1.0-alpha.2'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$output = Join-Path $root 'build/package'
if (Test-Path -LiteralPath $output) { throw 'Choose a clean checkout before packaging.' }
New-Item -ItemType Directory -Path $output | Out-Null
$items = @('assets/hero.svg', 'ROADMAP.md', 'CONTRIBUTING.md', 'NOTICE.md', 'licenses/ndsrecomp-LICENSE.txt', 'licenses/GPL-3.0.txt', 'licenses/libslirp-COPYRIGHT.txt',
    'config/por_arm7.toml', 'config/por_arm9.toml', 'docs/SETUP.md', 'patches/ndsrecomp-msvc.patch', 'patches/ndsrecomp-windows.patch', 'patches/ndsrecomp-cpor-ui.patch',
    'tools/Bootstrap.cs', 'tools/Session.ps1', 'tools/generate_banks.py', 'tools/verify_package.py', 'tools/Package.ps1', 'docs/RELEASE_SECURITY_GATE.md',
    'game.toml', 'recomplauncher.json', 'README.md', 'CHANGELOG.md')
foreach ($id in 26..39) { $items += ('config/por_arm9_overlay_{0:D3}_022E01A0.toml' -f $id) }
foreach ($item in $items) {
    $parent = Split-Path -Parent $item
    if ($parent) { New-Item -ItemType Directory -Force -Path (Join-Path $output $parent) | Out-Null }
    Copy-Item -LiteralPath (Join-Path $root $item) -Destination (Join-Path $output $item) -Recurse
}
$compiler = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
Push-Location $output
try {
    & $compiler /nologo /target:exe /out:CPOR.exe '.\tools\Bootstrap.cs'
    if ($LASTEXITCODE -ne 0) { throw 'Bootstrap compilation failed.' }
} finally { Pop-Location }
& py.exe -3 (Join-Path $output 'tools/verify_package.py') $output
if ($LASTEXITCODE -ne 0) { throw 'Package verification failed.' }
$zip = Join-Path $root "build/CPOR-v$Version-Windows-x64.zip"
Compress-Archive -Path (Join-Path $output '*') -DestinationPath $zip
Get-FileHash -LiteralPath $zip -Algorithm SHA256
