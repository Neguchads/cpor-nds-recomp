$ErrorActionPreference = 'Stop'
# Some Windows process hosts omit empty Git config values when launching PowerShell.
if ($env:GIT_CONFIG_COUNT) {
    $count = [int]$env:GIT_CONFIG_COUNT
    for ($index = 0; $index -lt $count; $index++) {
        if (-not (Test-Path "Env:GIT_CONFIG_KEY_$index") -or -not (Test-Path "Env:GIT_CONFIG_VALUE_$index")) {
            Remove-Item Env:GIT_CONFIG_COUNT
            break
        }
    }
}
$env:PSModulePath = Join-Path $PSHOME 'Modules'
$root = Split-Path -Parent $PSScriptRoot
$data = $env:CPOR_DATA
$game = $env:CPOR_GAME
if (-not $data -or -not $game) { throw 'Missing game or data directory.' }
New-Item -ItemType Directory -Force -Path $data | Out-Null

function Invoke-Checked {
    param([string]$Executable, [string[]]$Arguments)
    & $Executable @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Executable failed with exit code $LASTEXITCODE." }
}

function Get-Cmake {
    $command = Get-Command cmake.exe -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
    if (-not (Test-Path -LiteralPath $vswhere)) { throw 'Install Visual Studio 2022 Build Tools with C++ and CMake.' }
    $vs = & $vswhere -latest -version '[17.0,18.0)' -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    $cmake = Join-Path $vs 'Common7/IDE/CommonExtensions/Microsoft/CMake/CMake/bin/cmake.exe'
    if (-not (Test-Path -LiteralPath $cmake)) { throw 'Visual Studio CMake tools were not found.' }
    return $cmake
}

function Enable-VisualStudioEnvironment {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
    $vs = & $vswhere -latest -version '[17.0,18.0)' -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    $devcmd = Join-Path $vs 'Common7/Tools/VsDevCmd.bat'
    $environment = & cmd.exe /d /s /c "`"$devcmd`" -no_logo -arch=x64 -host_arch=x64 >nul && set"
    if ($LASTEXITCODE -ne 0) { throw 'Could not initialize the Visual Studio environment.' }
    foreach ($line in $environment) {
        $separator = $line.IndexOf('=')
        if ($separator -gt 0) {
            [Environment]::SetEnvironmentVariable($line.Substring(0, $separator), $line.Substring($separator + 1), 'Process')
        }
    }
    $script:Ninja = Join-Path $vs 'Common7/IDE/CommonExtensions/Microsoft/CMake/Ninja/ninja.exe'
    if (-not (Test-Path -LiteralPath $script:Ninja)) { throw 'Visual Studio Ninja was not found.' }
}

function Apply-DependencyPatch {
    param([string]$PatchName, [string[]]$Files)
    $patch = Join-Path $root ('patches/' + $PatchName)
    $changes = & git.exe -C $nds status --porcelain -- @Files
    if ($changes) {
        Invoke-Checked git.exe @('-C', $nds, 'apply', '--reverse', '--check', $patch)
        return
    }
    if ($env:CPOR_NDS_ROOT) { throw "Apply $PatchName to the development checkout first." }
    Invoke-Checked git.exe @('-C', $nds, 'apply', '--check', $patch)
    $backup = Join-Path $cache ('patch-backup-' + [Guid]::NewGuid().ToString('N'))
    foreach ($file in $Files) {
        $copy = Join-Path $backup $file
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $copy) | Out-Null
        Copy-Item -LiteralPath (Join-Path $nds $file) -Destination $copy
        (Get-FileHash -LiteralPath $copy -Algorithm SHA256).Hash | Set-Content -LiteralPath ($copy + '.sha256')
    }
    Invoke-Checked git.exe @('-C', $nds, 'apply', $patch)
}

$hash = (Get-FileHash -LiteralPath $game -Algorithm SHA256).Hash.ToLowerInvariant()
if ($hash -ne '1174a36fd91f79e95e90b76aa1268af8fc09f69c04cc8e5b4ff791e872254abd') {
    throw 'Select the exact USA ACBE revision 0 ROM.'
}
$active = Join-Path $data 'active-build.json'
if ($env:CPOR_MODE -eq '--prepare') {
    Write-Output 'progress 0.02 Checking build prerequisites'
    $cmake = Get-Cmake
    $null = Get-Command git.exe -ErrorAction Stop
    $null = Get-Command py.exe -ErrorAction Stop
    $null = Get-Command clang.exe -ErrorAction Stop
    $null = Get-Command clang++.exe -ErrorAction Stop
    Enable-VisualStudioEnvironment
    $cache = Join-Path $data 'cache'
    New-Item -ItemType Directory -Force -Path $cache | Out-Null
    $nds = $env:CPOR_NDS_ROOT
    if (-not $nds) {
        $nds = Join-Path $cache 'ndsrecomp'
        if (-not (Test-Path -LiteralPath $nds)) {
            Invoke-Checked git.exe @('clone', '--filter=blob:none', '--no-checkout', 'https://github.com/RetroPortingToolKit/ndsrecomp.git', $nds)
            Invoke-Checked git.exe @('-C', $nds, 'checkout', '--detach', 'ede0967b0f1ac2c4d0202a116bb05cd1dacfeded')
            Invoke-Checked git.exe @('-C', $nds, 'submodule', 'update', '--init', '--recursive')
        }
        $revision = (& git.exe -C $nds rev-parse HEAD).Trim()
        if ($revision -ne 'ede0967b0f1ac2c4d0202a116bb05cd1dacfeded') { throw 'Unexpected ndsrecomp revision.' }
        Invoke-Checked git.exe @('-C', $nds, 'submodule', 'update', '--init', '--recursive')
    }
    Apply-DependencyPatch 'ndsrecomp-msvc.patch' @('runner/CMakeLists.txt')
    Apply-DependencyPatch 'ndsrecomp-windows.patch' @(
        'runner/vendor/melonds/net/Net_Slirp.h', 'runner/vendor/melonds/net/Net_Slirp.cpp',
        'runner/vendor/melonds/net/libslirp/src/slirp.h', 'runner/vendor/melonds/net/libslirp/src/tftp.c',
        'runner/src/host_info.cpp')
    Apply-DependencyPatch 'ndsrecomp-cpor-ui.patch' @('runner/src/frontend.cpp')
    $sdl = $env:CPOR_SDL_ROOT
    if (-not $sdl) {
        $sdl = Join-Path $cache 'SDL3-3.2.28'
        if (-not (Test-Path -LiteralPath $sdl)) {
            $zip = Join-Path $cache 'SDL3-devel-3.2.28-VC.zip'
            if (-not (Test-Path -LiteralPath $zip)) {
                Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/libsdl-org/SDL/releases/download/release-3.2.28/SDL3-devel-3.2.28-VC.zip' -OutFile $zip
            }
            if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne 'DC8328A923643A19A53E54CA418E8E2AC49F3CF6C95E90BBEBF758CD3A00C2FB') { throw 'SDL archive hash mismatch.' }
            Expand-Archive -LiteralPath $zip -DestinationPath $cache
        }
    }
    if (-not (Test-Path -LiteralPath (Join-Path $sdl 'lib/x64/SDL3.lib'))) {
        throw 'SDL extraction is incomplete. Move the SDL cache folder aside and retry.'
    }
    $build = Join-Path $data ('build/' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $build -Force | Out-Null
    $zlib = $env:CPOR_ZLIB_ROOT
    if (-not $zlib) {
        $zsource = Join-Path $cache 'zlib-source'
        if (-not (Test-Path -LiteralPath $zsource)) {
            Invoke-Checked git.exe @('clone', '--no-checkout', 'https://github.com/madler/zlib.git', $zsource)
            Invoke-Checked git.exe @('-C', $zsource, 'checkout', '--detach', '51b7f2abdade71cd9bb0e7a373ef2610ec6f9daf')
        }
        if ((& git.exe -C $zsource rev-parse HEAD).Trim() -ne '51b7f2abdade71cd9bb0e7a373ef2610ec6f9daf') {
            throw 'Unexpected zlib revision.'
        }
        $zbuild = Join-Path $build 'zlib-build'
        $zlib = Join-Path $build 'zlib-install'
        Invoke-Checked $cmake @('-S', $zsource, '-B', $zbuild, '-G', 'Visual Studio 17 2022', '-A', 'x64',
            "-DCMAKE_INSTALL_PREFIX=$zlib", '-DZLIB_BUILD_EXAMPLES=OFF')
        Invoke-Checked $cmake @('--build', $zbuild, '--config', 'Release', '--target', 'install', '--parallel', '4')
    }
    Write-Output 'progress 0.15 Building the recompiler'
    $compilerBuild = Join-Path $build 'compiler'
    Invoke-Checked $cmake @('-S', (Join-Path $nds 'recompiler'), '-B', $compilerBuild, '-G', 'Visual Studio 17 2022', '-A', 'x64')
    Invoke-Checked $cmake @('--build', $compilerBuild, '--config', 'Release', '--target', 'nds_recompile', '--parallel', '4')
    $compiler = Join-Path $compilerBuild 'Release/nds_recompile.exe'
    Write-Output 'progress 0.35 Generating private game banks'
    $generated = Join-Path $build 'title'
    Invoke-Checked py.exe @('-3', (Join-Path $root 'tools/generate_banks.py'), '--rom', $game, '--compiler', $compiler, '--out', $generated)
    $system = Join-Path $build 'system'
    New-Item -ItemType Directory -Path $system | Out-Null
    foreach ($cpu in @('9', '7')) {
        Invoke-Checked $compiler @('--config', (Join-Path $nds "bios/freebios$cpu.toml"), '--bin', (Join-Path $nds "third_party/freebios/drastic_bios_arm$cpu.bin"), '--out', $system, '--bank', "freebios_arm$cpu")
    }
    Write-Output 'progress 0.65 Building the Windows runner'
    $clang = (Get-Command clang.exe -ErrorAction Stop).Source
    $clangxx = (Get-Command clang++.exe -ErrorAction Stop).Source
    $runnerBuild = Join-Path $build 'runner'
    Invoke-Checked $cmake @('-S', (Join-Path $nds 'runner'), '-B', $runnerBuild, '-G', 'Ninja',
        "-DCMAKE_MAKE_PROGRAM=$Ninja", "-DCMAKE_C_COMPILER=$clang", "-DCMAKE_CXX_COMPILER=$clangxx",
        '-DCMAKE_BUILD_TYPE=Release', '-DNDS_BUILD_PROFILE=release', '-DCMAKE_CXX_FLAGS=-DNOMINMAX',
        "-DNDS_GENERATED_DIR=$system", "-DNDS_TITLE_BANK_DIR=$(Join-Path $generated 'banks')",
        '-DNDS_TITLE_ROM_SHA1=382602e3615b2282eead584014125e71b5b0f033',
        "-DNDS_RECOMP_UI_ROOT=$(Join-Path $nds 'third_party/recomp-ui')",
        "-DSDL3_DIR=$(Join-Path $sdl 'cmake')", "-DZLIB_INCLUDE_DIR=$(Join-Path $zlib 'include')",
        "-DZLIB_LIBRARY=$(Join-Path $zlib 'lib/zlibstatic.lib')", '-DNDS_BOOTSTRAP_FIRMWARE=ON',
        '-DNDS_RETAIL_BIOS_BANKS=OFF', '-DNDS_ACCELERATED_RENDERER=OPENGL')
    Invoke-Checked $cmake @('--build', $runnerBuild, '--target', 'nds_runner', '--parallel', '4')
    $runner = Join-Path $runnerBuild 'nds_runner.exe'
    Copy-Item -LiteralPath (Join-Path $sdl 'lib/x64/SDL3.dll') -Destination (Split-Path -Parent $runner)
    if (-not (Test-Path -LiteralPath $runner)) { throw 'Runner was not produced.' }
    @{ runner = $runner.Substring($data.TrimEnd('\').Length + 1); romSha256 = $hash } |
        ConvertTo-Json | Set-Content -LiteralPath ($active + '.new') -Encoding UTF8
    Move-Item -LiteralPath ($active + '.new') -Destination $active -Force
    Write-Output 'progress 1 Ready'
    exit 0
}
if ($env:CPOR_MODE -ne '--play') { throw 'Unknown mode.' }
$buildInfo = Get-Content -LiteralPath $active -Raw | ConvertFrom-Json
if ($buildInfo.romSha256 -ne $hash) { throw 'Prepare this ROM first.' }
$runner = Join-Path $data $buildInfo.runner
if (-not (Test-Path -LiteralPath $runner)) { throw 'Prepared runner is missing. Run setup again.' }
$saves = Join-Path $data 'saves'
$session = Join-Path $data ('logs/' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [Guid]::NewGuid().ToString('N').Substring(0, 6))
New-Item -ItemType Directory -Force -Path $saves, $session, (Join-Path $data 'run/savestates') | Out-Null
$arguments = @('--interactive', '--rom', ('"' + $game + '"'), '--config', ('"' + (Join-Path $root 'game.toml') + '"'),
    '--freebios', '--generated-firmware', '--boot', 'direct', '--network', 'off', '--wfc', 'off', '--local-wireless', 'off',
    '--save-path', ('"' + (Join-Path $saves 'portrait-of-ruin.sav') + '"'),
    '--runtime-settings-path', ('"' + (Join-Path $saves 'settings.ini') + '"'),
    '--savestate-dir', ('"' + (Join-Path $data 'run/savestates') + '"'),
    '--firmware-state-path', ('"' + (Join-Path $data 'run/firmware_state.bin') + '"'), '--no-coverage-manifest')
$record = @{ started = (Get-Date).ToUniversalTime().ToString('o'); romSha256 = $hash
    runnerSha256 = (Get-FileHash -LiteralPath $runner -Algorithm SHA256).Hash }
$record | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $session 'session.json') -Encoding UTF8
$process = Start-Process -FilePath $runner -ArgumentList ($arguments -join ' ') -WorkingDirectory (Split-Path -Parent $runner) -PassThru -Wait `
    -RedirectStandardOutput (Join-Path $session 'stdout.log') -RedirectStandardError (Join-Path $session 'stderr.log')
$record.exitCode = $process.ExitCode
$record.ended = (Get-Date).ToUniversalTime().ToString('o')
$record | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $session 'session.json') -Encoding UTF8
exit $process.ExitCode
