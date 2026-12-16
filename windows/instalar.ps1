# Stardive-Windows: comprueba/instala lo que el puente necesita en Windows.
# No instala nada del iPhone/Android: eso va en docs/WINDOWS.md (SideStore / ADB).
$ErrorActionPreference = "Stop"

function Tiene($cmd) { $null -ne (Get-Command $cmd -ErrorAction SilentlyContinue) }

if (-not (Tiene python)) {
    Write-Host "Falta Python 3.10+. Instalando con winget..."
    winget install -e --id Python.Python.3.12
    Write-Host "Cierra y abre PowerShell y vuelve a ejecutar este script."
    exit 1
}
python --version

if (-not (Tiene adb)) {
    Write-Host "Falta adb (solo hace falta para Android). Instalando platform-tools con winget..."
    winget install -e --id Google.PlatformTools
    Write-Host "Si adb sigue sin verse, cierra y abre PowerShell."
} else {
    adb version | Select-Object -First 1
}

if (-not $env:STARDIVE_BRIDGE_TOKEN) {
    $token = -join ((48..57) + (97..122) | Get-Random -Count 40 | ForEach-Object { [char]$_ })
    [Environment]::SetEnvironmentVariable("STARDIVE_BRIDGE_TOKEN", $token, "User")
    $env:STARDIVE_BRIDGE_TOKEN = $token
    Write-Host ""
    Write-Host "Token del puente creado y guardado en tus variables de usuario."
    Write-Host "Pon EL MISMO valor en asistenta como PA_MOVIL_PUENTE_TOKEN (en su .env, no por chat):"
    Write-Host "  $token"
}

Write-Host ""
Write-Host "Listo. Siguiente: docs/WINDOWS.md (iPhone con SideStore/iCTRL, Android con ADB)"
Write-Host "y luego:  .\windows\arrancar-puente.ps1 -Iphone 192.168.1.20:8200 -Android"
