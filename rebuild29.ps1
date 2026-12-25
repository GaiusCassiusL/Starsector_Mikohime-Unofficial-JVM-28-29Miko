#requires -Version 7.2
param([ValidateRange(1,128)][int]$Jobs = [Math]::Min(20, [Environment]::ProcessorCount),
      [switch]$InstallBuildTools)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
foreach ($output in 'stage29','check29','jdk-28+29Miko.zip') {
    if (Test-Path $output) { throw "Move existing $output before packaging again" }
}
& ./setup29.ps1 -InstallBuildTools:$InstallBuildTools
$env:JOBS = $Jobs
$env:BOOT_JDK = ''
$env:MSYSTEM = 'MSYS'
$env:CHERE_INVOKING = '1'
& .\.tools\msys64\usr\bin\bash.exe -lc 'bash build29.sh'
if ($LASTEXITCODE) {
    Get-Content config.log,build29.log -Tail 40 -ErrorAction SilentlyContinue
    throw 'OpenJDK build failed'
}
& ./package29.ps1
