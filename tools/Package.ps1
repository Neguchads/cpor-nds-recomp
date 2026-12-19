$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$output = Join-Path $root 'build/package'
if (Test-Path -LiteralPath $output) { throw 'Choose a clean checkout before packaging.' }
New-Item -ItemType Directory -Path $output | Out-Null
foreach ($item in @('config', 'docs/SETUP.md', 'tools/Bootstrap.cs', 'tools/Session.ps1',
    'tools/generate_banks.py', 'tools/Package.ps1', 'game.toml', 'recomplauncher.json', 'README.md', 'CHANGELOG.md')) {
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
$zip = Join-Path $root 'build/CPOR-v0.1.0-alpha.1-Windows-x64.zip'
Compress-Archive -Path (Join-Path $output '*') -DestinationPath $zip
Get-FileHash -LiteralPath $zip -Algorithm SHA256
