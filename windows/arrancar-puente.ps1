# Arranca el puente asistenta -> iPhone (iCTRL) / Android (ADB) en este PC.
# Ejemplos:
#   .\windows\arrancar-puente.ps1 -Iphone 192.168.1.20:8200
#   .\windows\arrancar-puente.ps1 -Android
#   .\windows\arrancar-puente.ps1 -Iphone 192.168.1.20:8200 -Android
#   .\windows\arrancar-puente.ps1 -Mock        # probar sin teléfono
param(
    [string]$Iphone = "",
    [switch]$Android,
    [switch]$Mock,
    [string]$Escuchar = "127.0.0.1",
    [int]$Puerto = 8790
)
$ErrorActionPreference = "Stop"
$raiz = Split-Path -Parent $PSScriptRoot

if (-not $env:STARDIVE_BRIDGE_TOKEN) {
    $env:STARDIVE_BRIDGE_TOKEN = [Environment]::GetEnvironmentVariable("STARDIVE_BRIDGE_TOKEN", "User")
}
if (-not $env:STARDIVE_BRIDGE_TOKEN) {
    throw "Falta STARDIVE_BRIDGE_TOKEN. Ejecuta primero .\windows\instalar.ps1"
}

$argsPuente = @("$raiz\windows\puente.py", "--host", $Escuchar, "--puerto", $Puerto)
if ($Mock) { $argsPuente += "--mock" }
if ($Iphone) { $argsPuente += @("--iphone", $Iphone) }
if ($Android) { $argsPuente += "--android" }
if (-not ($Mock -or $Iphone -or $Android)) {
    throw "Di qué puentear: -Iphone ip:8200, -Android o -Mock."
}

Write-Host "Puente en http://${Escuchar}:$Puerto (Ctrl+C para parar)."
Write-Host "En asistenta: PA_MOVIL_PUENTE=1 y PA_MOVIL_PUENTE_TOKEN con el mismo token."
python @argsPuente
