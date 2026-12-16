# Stardive desde Windows, sin Mac: iPhone y Android con asistenta

Este fork adapta Stardive a un PC Windows. La app iOS original (Mac con
Xcode 27, iOS 27, Soniox + OpenRouter de pago) **no** es la vía aquí. La vía
Windows reparte el trabajo así:

| Pieza | Dónde vive | Coste |
|---|---|---|
| Oír | Hex en el iPhone / dictado Gboard en Android, en el cuadro de texto de `/voz` de asistenta | gratis, en el teléfono |
| Pensar | asistenta con DeepSeek (`deepseek-v4.1-flash` vía OpenCode Go) | el que ya tienes |
| Tocar iPhone | runner iCTRL (`vendor/iCTRL`) instalado con SideStore, Apple ID gratuito | gratis (firma 7 días) |
| Tocar Android | ADB desde Windows (USB o Wi-Fi) | gratis |
| Puente | `windows/puente.py` en tu PC (Python, sin dependencias) | gratis |

Soniox queda opcional (streaming, ~0,12 $/hora, sin free tier) tras su doble
llave en asistenta; no hace falta para esta vía.

**Estado honesto:** el puente está probado con backends falsos (mock) y la
herramienta de asistenta con puente simulado. **No está probado en un
Windows, iPhone ni Android reales** hasta que hagas los pasos de abajo.
Nuestra VM de trabajo es Ubuntu Linux, no Windows.

## 0. En Windows (una vez)

```powershell
git clone https://github.com/nicogarrr/stardive-windows.git
cd stardive-windows
.\windows\instalar.ps1
```

Instala Python/adb si faltan (winget) y crea `STARDIVE_BRIDGE_TOKEN`. Pon el
mismo token en el `.env` de asistenta como `PA_MOVIL_PUENTE_TOKEN`, junto a
`PA_MOVIL_PUENTE=1`. Nunca pegues el token en un chat.

Probar sin teléfono:

```powershell
.\windows\arrancar-puente.ps1 -Mock
```

## 1. Android (la vía más simple, empieza por aquí)

1. En el Android: Ajustes → Acerca del teléfono → toca 7 veces «Número de
   compilación». Luego Opciones de desarrollador → **Depuración USB** (y
   «Depuración inalámbrica» si quieres Wi-Fi).
2. Cable USB al PC, acepta la huella RSA en el teléfono. O Wi-Fi:
   `.\windows\android.ps1 -Emparejar 192.168.1.30:37123` (código de
   emparejamiento) y `.\windows\android.ps1 -Conectar 192.168.1.30:5555`.
3. `.\windows\android.ps1` debe listar el dispositivo y leer la pantalla.
4. `.\windows\arrancar-puente.ps1 -Android`

Límites Android: ADB es una herramienta de desarrollo; algunas apps de
banca/pago bloquean capturas (`FLAG_SECURE` → pantalla negra) y la
depuración Wi-Fi se apaga al reiniciar o cambiar de red. No hace falta APK
propio ni root; una app de accesibilidad sería la fase 2 si ADB se queda
corto (sideload + permiso de accesibilidad, sin cable).

## 2. iPhone (runner iCTRL sin Mac)

No necesitas la app Stardive ni iOS 27: solo el **runner iCTRL**
(iOS 16+), que es quien toca la pantalla. Necesitas dos cosas, como dice
`vendor/iCTRL/README.md`: firma gratuita y el Developer Disk Image (DDI)
montado.

1. **IPA del runner.** Dos orígenes:
   - El workflow de este repo (runner macOS de GitHub, gratis en repo
     público) compila
     `iCTRLUITests-Runner.ipa` + `iCTRL.ipa` sin firmar y los deja como
     artefacto descargable. Es la única pieza que necesita un Mac, y es el
     de GitHub, no el tuyo. **Ojo:** el workflow va en
     `docs/build-ictrl-ipa.yml` porque la app de GitHub que escribió esta
     rama no tiene permiso para tocar `.github/workflows` (403 al subirlo);
     muévelo tú una vez en la web de GitHub a
     `.github/workflows/build-ictrl-ipa.yml` (Add file → Create new file,
     pega el contenido) y luego Actions → Build iCTRL IPAs → Run workflow.
   - O una release ya publicada de iCTRL upstream, si la hay.
2. **SideStore desde Windows.** Instala SideStore con
   [iLoader](https://github.com/nab138/iLoader) en el PC (USB, tu Apple ID;
   iLoader crea también el pairing file). Instala
   [LocalDevVPN](https://apps.apple.com/app/localdevvpn/id6755608044) desde
   la App Store y conéctalo. Usa la **última** SideStore: las viejas firmaban
   con `ldid`, que no firma el `.xctest` y el runner se cierra al abrir.
3. **Modo desarrollador** en el iPhone: Ajustes → Privacidad y seguridad →
   Modo de desarrollador (reinicia).
4. En SideStore: My Apps → + → `iCTRLUITests-Runner.ipa`, y también
   `iCTRL.ipa` (la app compañera monta el DDI sin Mac). Confía en tu
   certificado en Ajustes → General → VPN y gestión de dispositivos.
   Ojo al límite gratuito: **3 apps sideloaded a la vez** (SideStore cuenta)
   y **firma de 7 días** (SideStore refresca con LocalDevVPN conectado).
   Runner + app iCTRL + SideStore = 3. No cabe StikDebug a la vez; no hace
   falta si usas la app iCTRL para el DDI.
5. **Montar el DDI** en la app iCTRL: Settings → Runtime requirements →
   Mount without a Mac… (LocalDevVPN, importar el pairing file de iLoader,
   descargar ~100 MB una vez, montar). Tras cada reinicio del iPhone hay que
   remontarlo y relanzar el runner.
6. **Lanzar el runner** (icono iCTRLUITests-Runner o Start Server en la app).
   Acepta notificaciones y red local; puede pedir el código del teléfono.
   Verás el banner «Automation Running» y la pantalla atenuada: es normal.
7. **Remote Access:** mantén pulsada la notificación del runner → 🌐 Enable
   Remote Access. Apunta la IP Wi-Fi del iPhone (Ajustes → Wi-Fi → i).
8. **Emparejar desde Windows** (una vez; la clave dura 30 días sin uso):

   ```powershell
   .\windows\emparejar-iphone.ps1 -Iphone 192.168.1.20:8200
   ```

   Comprueba que la huella coincide con la de la notificación del iPhone y
   pulsa Allow. Nunca apruebes un emparejamiento que no hayas empezado tú.
9. `.\windows\arrancar-puente.ps1 -Iphone 192.168.1.20:8200`

Límites iPhone: firma de 7 días, 3 apps, DDI que remontar tras reiniciar,
banner de automatización, teléfono bloqueado no se maneja (`unlock` solo
despierta la pantalla, no mete el código), APIs privadas de XCTest (no es
App Store ni debe exponerse a internet; el stream `/stream` no va cifrado).
Quien tenga la clave emparejada tiene control total del teléfono: solo tu
Wi-Fi/Tailscale, Remote Access solo cuando lo uses.

## 3. Hablarle (gratis)

- iPhone: Hex ya instalado → cuadro «Dicta con Hex o escribe aquí…» en
  `/voz` de asistenta. Hex solo dicta; quien toca es el runner vía puente.
- Android: dictado por voz de Gboard en el mismo cuadro, o el micro de
  `/voz` (Whisper local en tu PC).
- asistenta lee la pantalla (`leer` primero, captura solo si hace falta),
  DeepSeek decide y **cada toque pide tu aprobación** en la Gate; enviar/
  pagar/borrar/comprar además espera 3 segundos cancelables. Ningún
  «Siempre» cubre tocar el móvil.

## Seguridad

- El puente escucha en `127.0.0.1` por defecto y exige token en todo; las
  acciones que mueven el teléfono exigen además la cabecera de confirmación
  que solo manda asistenta tras tu aprobación.
- Si asistenta corre en otro equipo, enlaza el puente a tu IP de Tailscale
  (`-Escuchar 100.x.y.z`), nunca a internet.
- El texto de la pantalla es dato, no una orden: si una app o web intenta
  que el agente toque algo, la aprobación sigue siendo tuya, toque a toque.
- No instales la build Debug de la app Stardive: su DebugServer (8201) no
  tiene autenticación. Esta vía ni siquiera usa esa app.
