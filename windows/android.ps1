# Android por ADB desde Windows: estado y conexión Wi-Fi (depuración inalámbrica).
# Uso:
#   .\windows\android.ps1                 # lista dispositivos y prueba lectura
#   .\windows\android.ps1 -Emparejar 192.168.1.30:37123   # código de emparejamiento
#   .\windows\android.ps1 -Conectar  192.168.1.30:5555
param([string]$Emparejar = "", [string]$Conectar = "")
$ErrorActionPreference = "Stop"

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    throw "Falta adb. Ejecuta .\windows\instalar.ps1"
}
if ($Emparejar) {
    Write-Host "En el Android: Ajustes -> Opciones de desarrollador -> Depuración inalámbrica"
    Write-Host "-> Emparejar con código. Escribe el código de 6 dígitos cuando adb lo pida."
    adb pair $Emparejar
}
if ($Conectar) { adb connect $Conectar }

adb devices
$listos = (adb devices) -match "`tdevice$"
if (-not $listos) {
    Write-Host ""
    Write-Host "Ningún Android listo. Por USB: activa Depuración USB y acepta la huella RSA."
    Write-Host "Por Wi-Fi: -Emparejar ip:puerto (el de emparejar) y luego -Conectar ip:puerto."
    exit 1
}
Write-Host "Modelo: $(adb shell getprop ro.product.model)"
Write-Host "Probando lectura de pantalla (uiautomator)..."
adb shell uiautomator dump /sdcard/stardive-window.xml | Out-Null
adb exec-out cat /sdcard/stardive-window.xml | Select-Object -First 3
Write-Host "OK. Arranca el puente con: .\windows\arrancar-puente.ps1 -Android"
