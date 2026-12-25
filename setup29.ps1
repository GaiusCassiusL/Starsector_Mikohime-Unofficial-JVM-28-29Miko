#requires -Version 7.2
param([switch]$InstallBuildTools)
$ErrorActionPreference = 'Stop'
if (!$IsWindows -or ![Environment]::Is64BitProcess) { throw 'Use Windows x64 PowerShell 7.2 or newer' }
if ($PSScriptRoot -match '\s') { throw 'Use a short checkout path without spaces' }
Set-Location $PSScriptRoot
$cache = "$PSScriptRoot\.tools\downloads"
New-Item -ItemType Directory -Force $cache | Out-Null
$deps = Get-Content dependencies.json -Raw | ConvertFrom-Json
function Get-VerifiedDownload($name) {
    $dep = $deps | Where-Object file -eq $name
    if (!$dep) { throw "Missing dependency $name" }
    $path = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $path)) {
        Write-Host "Downloading $name"
        curl.exe --fail --location --silent --show-error --retry 3 --output "$path.part" $dep.url
        if ($LASTEXITCODE) { throw "Download failed for $name" }
        if ((Get-FileHash "$path.part").Hash -ne $dep.sha256) { throw "Checksum mismatch for $name" }
        Move-Item -LiteralPath "$path.part" -Destination $path
    }
    if ((Get-FileHash $path).Hash -ne $dep.sha256) { throw "Checksum mismatch for $path" }
    return $path
}
function Test-Compiler {
    $finder = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (!(Test-Path $finder)) { return $false }
    $vs = & $finder -latest -products '*' -version '[17.0,18.0)' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    return ($vs -and (Test-Path "${env:ProgramFiles(x86)}\Windows Kits\10\Include\10.0.26*\um\Windows.h"))
}
if (!(Test-Compiler)) {
    if (!$InstallBuildTools) { throw 'Install Visual Studio 2022 C++ x64 and Windows SDK 26100, or rerun with -InstallBuildTools.' }
    $installer = Get-VerifiedDownload 'vs_BuildTools.exe'
    if ((Get-AuthenticodeSignature $installer).Status -ne 'Valid') { throw 'Installer signature failed' }
    $proc = Start-Process -FilePath $installer -Wait -PassThru -WindowStyle Hidden -ArgumentList '--quiet --wait --norestart --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --add Microsoft.VisualStudio.Component.Windows11SDK.26100 --addProductLang en-US'
    if ($proc.ExitCode -eq 3010) { throw 'Restart Windows and rerun setup' }
    if ($proc.ExitCode -or !(Test-Compiler)) { throw "Build Tools installation failed ($($proc.ExitCode))" }
}
foreach ($file in 'stock29.zip','jtreg.zip','msys.tar.zst') {
    $archive = Get-VerifiedDownload $file
    $dest = if ($file -eq 'msys.tar.zst') { '.tools' } else { '.' }
    if ($file -eq 'msys.tar.zst' -and (Test-Path '.tools/msys64/usr/bin/bash.exe')) { continue }
    if ($file -eq 'msys.tar.zst' -and (Get-Command 7z.exe -ErrorAction SilentlyContinue)) {
        # Older Windows tar versions cannot decompress zstd directly.
        7z.exe x -y '-o.tools' $archive
        if ($LASTEXITCODE) { throw 'MSYS2 decompression failed' }
        $archive = '.tools/msys.tar'
    }
    tar.exe -xf $archive -C $dest
    if ($LASTEXITCODE) { throw "Extraction failed for $file" }
}
$packages = foreach ($dep in $deps) {
    if ($dep.file -like '*.pkg.tar.zst') {
        $null = Get-VerifiedDownload $dep.file
        ".tools/downloads/$($dep.file)"
    }
}
$env:CHERE_INVOKING = '1'
$env:MSYSTEM = 'MSYS'
& .\.tools\msys64\usr\bin\bash.exe -lc ("pacman -U --needed --noconfirm " + ($packages -join ' '))
if ($LASTEXITCODE) { throw 'MSYS2 package installation failed' }
Write-Host 'Windows build environment ready.'
