param(
    [switch]$Rebuild
)

$flutter = "C:\src\flutter\bin\flutter.bat"
$deviceId = "R5CY3057MRF"
$project = Split-Path -Parent $MyInvocation.MyCommand.Path

$env:PATH = "C:\src\flutter\bin;" + $env:PATH
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME

Set-Location $project

Write-Host "=== Flutter ===" -ForegroundColor Yellow
& $flutter --version

Write-Host "`n=== Dispositivos ===" -ForegroundColor Yellow
& $flutter devices

if ($Rebuild) {
    Write-Host "`n=== Limpiando proyecto... ===" -ForegroundColor Yellow
    & $flutter clean
    & $flutter pub get
}

Write-Host "`n=== Instalando en $deviceId ... ===" -ForegroundColor Green
Write-Host "Deja esta ventana abierta. Pulsa R para reiniciar la app tras cambios.`n" -ForegroundColor Cyan

& $flutter run -d $deviceId
