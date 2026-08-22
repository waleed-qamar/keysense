# Builds the KeySense release and packages it into a single setup .exe.
#
#   powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1
#
# Requires Inno Setup 6:  winget install --id JRSoftware.InnoSetup

param(
    [switch]$SkipFlutterBuild
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# --- version comes from pubspec so the installer can never disagree with the app
$pubspec = Get-Content (Join-Path $root 'pubspec.yaml') -Raw
if ($pubspec -notmatch '(?m)^version:\s*([0-9]+\.[0-9]+\.[0-9]+)') {
    throw 'Could not read version from pubspec.yaml'
}
$version = $Matches[1]
Write-Host "KeySense $version" -ForegroundColor Cyan

# --- the app locks its own DLLs while running
$running = Get-Process -Name 'keysense' -ErrorAction SilentlyContinue
if ($running) {
    Write-Host 'Stopping running KeySense...' -ForegroundColor Yellow
    $running | Stop-Process -Force
    Start-Sleep -Seconds 2
}

if (-not $SkipFlutterBuild) {
    Write-Host 'Building release...' -ForegroundColor Cyan
    & flutter build windows --release
    if ($LASTEXITCODE -ne 0) { throw 'flutter build failed' }
}

$releaseDir = Join-Path $root 'build\windows\x64\runner\Release'
if (-not (Test-Path (Join-Path $releaseDir 'keysense.exe'))) {
    throw "Release build not found at $releaseDir"
}

# --- Visual C++ runtime -------------------------------------------------------
# keysense.exe and every plugin DLL import msvcp140 / vcruntime140 /
# vcruntime140_1. A development machine has them because Visual Studio installed
# them; a clean Windows install may not, and the app then fails to start with no
# usable error. Microsoft supports app-local deployment of these DLLs, so they
# ship next to the executable rather than making users hunt for a redistributable.
$crtDlls = @('msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll')

$redistDir = $null
$vsRoots = @("$env:ProgramFiles\Microsoft Visual Studio", "${env:ProgramFiles(x86)}\Microsoft Visual Studio")
foreach ($vsRoot in $vsRoots) {
    if (-not (Test-Path $vsRoot)) { continue }
    $found = Get-ChildItem -Path $vsRoot -Recurse -Filter 'Microsoft.VC*.CRT' -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -like '*x64*' -and $_.FullName -notlike '*onecore*' } |
        Sort-Object FullName -Descending | Select-Object -First 1
    if ($found) { $redistDir = $found.FullName; break }
}

foreach ($dll in $crtDlls) {
    $target = Join-Path $releaseDir $dll
    if (Test-Path $target) { continue }

    $source = $null
    if ($redistDir -and (Test-Path (Join-Path $redistDir $dll))) {
        $source = Join-Path $redistDir $dll
    } elseif (Test-Path (Join-Path $env:SystemRoot "System32\$dll")) {
        # Same binary; redistributing it alongside an application is permitted.
        $source = Join-Path $env:SystemRoot "System32\$dll"
    }
    if (-not $source) {
        throw "Could not locate $dll to bundle. Install the VC++ redistributable or the VS C++ workload."
    }
    Copy-Item $source $target -Force
    Write-Host "Bundled $dll" -ForegroundColor DarkGray
}


# --- locate the Inno Setup compiler
$iscc = Get-Command 'iscc.exe' -ErrorAction SilentlyContinue
if ($iscc) {
    $isccPath = $iscc.Source
} else {
    $candidates = @(
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
    )
    $isccPath = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $isccPath) {
    throw 'Inno Setup 6 not found. Install it with: winget install --id JRSoftware.InnoSetup'
}

$outDir = Join-Path $root 'build\installer'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

Write-Host 'Packaging installer...' -ForegroundColor Cyan
& $isccPath "/DAppVersion=$version" (Join-Path $PSScriptRoot 'keysense.iss')
if ($LASTEXITCODE -ne 0) { throw 'Inno Setup compilation failed' }

$setup = Join-Path $outDir "KeySense-$version-setup.exe"
if (-not (Test-Path $setup)) { throw "Expected installer not produced: $setup" }

$sizeMb = [math]::Round((Get-Item $setup).Length / 1MB, 1)
$sha = (Get-FileHash $setup -Algorithm SHA256).Hash

Write-Host ''
Write-Host "Installer:  $setup" -ForegroundColor Green
Write-Host "Size:       $sizeMb MB"
Write-Host "SHA-256:    $sha"
Write-Host ''
Write-Host 'This build is UNSIGNED. Windows SmartScreen will warn on download' -ForegroundColor Yellow
Write-Host 'and first run. Publish the SHA-256 above alongside the download so' -ForegroundColor Yellow
Write-Host 'people can verify what they received.' -ForegroundColor Yellow
