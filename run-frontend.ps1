# Runs the HerHealth Flutter app in Chrome on http://localhost:5000
# The backend must be running first (herhealth-backend\run-backend.ps1).
# Usage (from this folder):  powershell -ExecutionPolicy Bypass -File .\run-frontend.ps1
#   Other device:  ... -File .\run-frontend.ps1 -Device emulator-5554 -ApiUrl http://10.0.2.2:8080

param(
    [string]$Device = 'chrome',
    [string]$ApiUrl = ''
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

# Use the portable Flutter SDK in %USERPROFILE%\dev if flutter is not on PATH
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    $env:Path = "$env:USERPROFILE\dev\flutter\bin;$env:Path"
}

flutter pub get

$runArgs = @('run', '-d', $Device)
if ($Device -eq 'chrome') {
    if (Get-NetTCPConnection -LocalPort 5000 -State Listen -ErrorAction SilentlyContinue) {
        Write-Host ''
        Write-Host 'Port 5000 is already in use: the app is probably already running in another window.' -ForegroundColor Yellow
        Write-Host 'Close that window (Ctrl+C), or just open http://localhost:5000 in Chrome.' -ForegroundColor Yellow
        exit 1
    }
    $runArgs += @('--web-port', '5000')
}
if ($ApiUrl) { $runArgs += "--dart-define=API_BASE_URL=$ApiUrl" }

flutter @runArgs
