<!-- mobile-factory:hero -->
<div align="center">
  <img src="docs/media/portada.jpg" width="860" alt="Ronda Par, conversaciones por parejas para comunidades">
  <h1>Ronda Par</h1>
  <p><strong>Una nueva conversación en cada ronda.</strong></p>
  <p>
    <a href="https://github.com/GianSandoval5/ronda_par/actions/workflows/ci.yml"><img alt="Flutter CI en main" src="https://github.com/GianSandoval5/ronda_par/actions/workflows/ci.yml/badge.svg?branch=main"></a>
    <a href="https://docs.flutter.dev/install/archive"><img alt="Flutter 3.50.3" src="https://img.shields.io/badge/Flutter-3.50.3-096995?logo=flutter"></a>
    <a href="https://github.com/GianSandoval5/MobileLab"><img alt="MobileLab 1.1.0" src="https://img.shields.io/badge/MobileLab-1.1.0-00665F"></a>
    <a href="LICENSE"><img alt="Licencia MIT" src="https://img.shields.io/badge/Licencia-MIT-103838"></a>
  </p>
  <p><a href="#uso">Recorrido</a> · <a href="#inicio">Instalación</a> · <a href="#datos">Datos</a> · <a href="#pruebas">Pruebas</a> · <a href="#arquitectura">Arquitectura</a> · <a href="#limites">Próximos pasos</a> · <a href="CONTRIBUTING.md">Contribuir</a></p>
</div>

<a id="uso"></a>
## El reto de romper el hielo

Llegan cinco personas a un meetup. Hay dos mesas para conversar en parejas. ¿Cómo consigues que todas se conozcan y que nadie se quede esperando dos veces?

**Ronda Par** permite dirigir la dinámica desde un teléfono. Escribe los alias, elige el número de rondas y anuncia las mesas. Con cinco participantes, cinco rondas producen diez parejas distintas y un descanso por persona. Con seis, cinco rondas producen quince parejas sin descansos.

### Del grupo al resumen

<div align="center">
  <img src="docs/media/inicio.png" width="18%" alt="Sesiones activas y cerradas">
  <img src="docs/media/grupo.png" width="18%" alt="Formulario con alias sintéticos">
  <img src="docs/media/programa.png" width="18%" alt="Programa de mesas por ronda">
  <img src="docs/media/ronda.png" width="18%" alt="Cronómetro, pregunta y parejas">
  <img src="docs/media/resumen.png" width="18%" alt="Conversaciones por persona">
</div>

Capturas de widgets de la app renderizados por Flutter con datos sintéticos y tipografía de prueba. La portada es una composición promocional.

1. **Inicio** muestra sesiones activas y cerradas. Actualiza desde el servicio o reintenta si se perdió la conexión.
2. **Nueva sesión** acepta entre 3 y 20 alias, separados por comas, punto y coma o saltos de línea. Prueba el grupo de ejemplo. Cada ronda dura entre 1 y 15 minutos.
3. **Programa** muestra cada rotación y permite copiarla al portapapeles. Puedes editar un grupo sin avance, duplicarlo o eliminarlo con confirmación.
4. **En vivo** reúne la pregunta de apertura, las mesas y el reloj. Pausa, reanuda o restablece el tiempo. Cada cierre es manual y requiere confirmación.
5. **Resumen** cuenta las conversaciones de las rondas cerradas y lista los encuentros por persona. Copia el resultado si quieres conservarlo. Desde el programa puedes reabrir el último cierre con el reloj restablecido.

### Prueba rápida

Abre **Comunidad Piura** y entra en la primera ronda. Alba conversa con Félix, Bruno con Eva y Cielo con Dani. Inicia el reloj, espera unos segundos, pausa y vuelve al inicio. Tras recargar, entra en la misma sesión para retomar el tiempo restante. También puedes inspeccionar **Círculo de diseño**, que incluye cinco alias y dos rondas cerradas.

<a id="inicio"></a>
## Instalación desde cero

### Herramientas

- [Flutter estable](https://docs.flutter.dev/install/archive) 3.50.3 con Dart 3.14.3. [Material UI](https://pub.dev/packages/material_ui) 1.5.0 y [http](https://pub.dev/packages/http) 1.6.0. Versiones resueltas en [pubspec.lock](pubspec.lock).
- [Android](https://docs.flutter.dev/platform-integration/android/setup) con JDK 17, Android SDK 36, herramientas de compilación, NDK 28.2.13676358 y emulador o dispositivo. Para iOS se necesita macOS con Xcode y simulador o equipo configurado.
- Python 3.10 o superior para la verificación de integración. [MobileLab 1.1.0](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0) en la computadora.

Abre una terminal en la carpeta donde guardas tus proyectos y clona el repositorio. Ejecuta los comandos siguientes en la raíz del proyecto, donde está [pubspec.yaml](pubspec.yaml).

```sh
git clone https://github.com/GianSandoval5/ronda_par.git
cd ronda_par
flutter doctor -v
flutter pub get
flutter devices
```

### Terminal 1 · MobileLab

Continúa en la misma terminal, en la raíz de `ronda_par`.

Elige el binario de tu sistema desde [Releases](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0), comprueba su SHA-256 y añade `mobilelab` al PATH. En Linux x64 puedes usar las siguientes órdenes desde la raíz del proyecto.

```sh
mkdir -p "$HOME/.local/bin"
curl -fL https://github.com/GianSandoval5/MobileLab/releases/download/v1.1.0/mobilelab-linux-amd64 -o "$HOME/.local/bin/mobilelab"
echo "263305e2a0168d01af3334b5a62029e85bf0b319c20d343b35f4b3573459f953  $HOME/.local/bin/mobilelab" | sha256sum -c - &&
  chmod +x "$HOME/.local/bin/mobilelab"
export PATH="$HOME/.local/bin:$PATH"
mobilelab version
mobilelab start --headless
```

En macOS verifica con `shasum -a 256` y en Windows con `Get-FileHash -Algorithm SHA256` usando el hash de tu plataforma. Para el modo interactivo ejecuta `mobilelab start`. Mantén abierto un único proceso en la carpeta de la app.

### Terminal 2 · Flutter

Abre otra terminal en la raíz de `ronda_par` y deja MobileLab en ejecución en la primera.

```sh
curl -fsS http://127.0.0.1:4566/api/meetups
flutter run
```

Selecciona un dispositivo móvil. En [main.dart](lib/main.dart) se elige el origen HTTP por plataforma. Sobrescríbelo al iniciar la app con `--dart-define=MOBILELAB_URL=...`. La variable contiene solo esquema, host y puerto. No incluyas la ruta del recurso ni credenciales.

| Entorno | Origen HTTP | Preparación |
| --- | --- | --- |
| Android Emulator | `http://10.0.2.2:4566` | Valor Android predeterminado |
| iOS Simulator | `http://127.0.0.1:4566` | Valor iOS predeterminado |
| Android físico por USB | `http://127.0.0.1:4566` | Ejecuta `adb reverse tcp:4566 tcp:4566` y cambia el origen |
| Equipo físico en Wi-Fi | `http://IP_PRIVADA_DEL_PC:4566` | Misma red privada, firewall limitado al dispositivo y servidor enlazado a la IP del PC |

```sh
# Android por USB, tras autorizar el dispositivo
adb reverse tcp:4566 tcp:4566
flutter run --dart-define=MOBILELAB_URL=http://127.0.0.1:4566
```

Para Wi-Fi sustituye `server.host` en [mobilelab.yaml](mobilelab.yaml) por la IP privada de tu computadora, reinicia el CLI y usa la misma dirección en Flutter. Autoriza la red local en iOS si el sistema lo solicita. Restaura el host al terminar. El APK debug usa la dirección del emulador por defecto. Para otra dirección vuelve a compilar con el mismo parámetro. El HTTP de desarrollo se habilita en el manifiesto debug de Android.

<a id="datos"></a>
## Datos y persistencia

[MobileLab](https://github.com/GianSandoval5/MobileLab) es un sandbox de desarrollo y CI. La [Data API SQLite](https://github.com/GianSandoval5/MobileLab/blob/master/docs/data-api.md) guarda documentos JSON en la computadora. La app necesita el proceso local para cargar o confirmar cambios. No requiere cuenta, alojamiento remoto, Hive ni SDK de eventos.

[mobilelab/data.yaml](mobilelab/data.yaml) declara la colección `meetups` y la clave `id`. El primer inicio carga [tres sesiones sintéticas](mobilelab/seeds/meetups.json) en `mobilelab/data.db`. Reiniciar con la misma carpeta conserva las modificaciones. El historial de peticiones del CLI es independiente.

| Acción | Contrato usado |
| --- | --- |
| Leer sesiones | `GET /api/meetups` devuelve una lista |
| Crear o reemplazar | `PUT /api/meetups/{id}` recibe y devuelve el documento completo |
| Eliminar | `DELETE /api/meetups/{id}` devuelve 204 |

El reloj guarda segundos acumulados y la marca de inicio en milisegundos UTC. Solo persiste al interactuar con la sesión. Al volver a la pantalla calcula el tiempo restante y nunca cierra una ronda automáticamente. Un error conserva la última lectura confirmada. Ante una demora, recarga antes de repetir la operación para comprobar si el servidor la recibió.

Si falla la conexión, revisa primero el `curl`, el puerto y la IP. Un 404 puede indicar que iniciaste MobileLab en otra carpeta. Usa exclusivamente datos ficticios. No expongas el puerto a Internet ni subas bases, estados, archivos de entorno o claves.

<a id="pruebas"></a>
## Verificación reproducible

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test --coverage
python3 scripts/run_mobilelab_checks.py .
flutter build apk --debug
```

- [Pruebas unitarias](test/unit/) de parejas, descansos, límites, tiempo, serialización, HTTP simulado y estado. La app no define un inicio de sesión. Los códigos 401 y 403 tienen pruebas de error HTTP.
- [Pruebas de widgets](test/widget/) de creación, validación, edición, reloj, cierre, reapertura, duplicación, eliminación y recuperación ante fallos. Se usa un repositorio en memoria solo en pruebas. La cobertura se guarda en `coverage/lcov.info`.
- [Integración real](scripts/verify_mobilelab.py) en una carpeta temporal con puerto libre y semillas propias. [El cliente Dart](tool/integration.dart) usa el adaptador de la app, crea y modifica una sesión, recupera su pausa tras reiniciar, la borra y confirma su ausencia después del segundo reinicio.
- El descargador de CI para Linux x64 comprueba el SHA-256. En otro sistema, con el CLI local instalado, ejecuta `MOBILELAB_BIN="$(command -v mobilelab)" python3 scripts/verify_mobilelab.py` o configura `MOBILELAB_BIN` con la ruta de tu binario.
- [Flutter CI](.github/workflows/ci.yml) repite los controles en GitHub Actions. La compilación debug genera `build/app/outputs/flutter-apk/app-debug.apk`. No distribuyas esa variante como versión de producción.

<a id="arquitectura"></a>
## Arquitectura

| Ubicación | Decisión |
| --- | --- |
| [lib/main.dart](lib/main.dart) | Compone URL, cliente, repositorio y estado por inyección |
| [domain](lib/features/meetups/domain/meetup.dart) | Modelo inmutable, rotaciones, reloj y contrato `MeetupRepository` |
| [data](lib/features/meetups/data/mobilelab.dart) | DTO validado, cliente HTTP inyectable, tiempo de espera y errores |
| [presentation](lib/features/meetups/presentation/) | Vistas, navegación y `Workshop` con `ChangeNotifier` y reloj inyectable |
| [mobilelab](mobilelab/) · [scripts](scripts/) · [tool](tool/) | Configuración, datos de demostración e integración |

El algoritmo fija un puesto y empareja posiciones opuestas de un anillo. En grupos impares se añade un puesto vacío. Quien coincida con él descansa. Para N personas se pueden realizar N rondas si son impares o N−1 si son pares. En un programa parcial puede haber personas que aún no hayan descansado. [Registro y referencias](docs/registro.md).

### Sustituir el sandbox

1. Define un contrato HTTPS con permisos por organizador, IDs globales e idempotencia al guardar. Incluye versiones para detectar dos cierres simultáneos.
2. Implementa `MeetupRepository.all`, `save` y `remove`. Traduce el DTO a `Meetup` y los fallos a `Problem`. Si hay paginación, carga todas las páginas antes de calcular los totales.
3. Usa una hora de referencia del servidor para el reloj compartido. Si se requiere sesión, gestiona credenciales en almacenamiento seguro fuera de la capa de dominio.
4. Inyecta el nuevo repositorio en `main.dart`, conserva las pruebas actuales y añade pruebas de sesión, permisos, conflictos y reintentos contra un entorno separado. Retira las semillas y el HTTP de desarrollo. En esta entrega no hay un backend de producción conectado.

<a id="limites"></a>
## Límites y hoja de ruta

La sesión la dirige una sola persona. No hay sincronización multiusuario, alarmas en segundo plano ni escritura sin conexión. El tiempo depende del reloj del dispositivo y se muestra en segundos enteros. El resumen cuenta asignaciones en rondas cerradas, no asistencia. Las preguntas se reutilizan después de la sexta ronda. Las validaciones automatizadas no sustituyen pruebas físicas de accesibilidad y permisos de red.

- [ ] Añadir un banco de preguntas configurable por actividad.
- [ ] Permitir bajas entre rondas sin repetir conversaciones anteriores.
- [ ] Probar el flujo en dispositivos Android e iOS con TalkBack y VoiceOver.

## Licencia y comunidad

[MIT](LICENSE) para el código original. Las dependencias conservan sus [avisos de terceros](THIRD_PARTY_NOTICES.md). Consulta [cambios](CHANGELOG.md), [contribución](CONTRIBUTING.md), [conducta](CODE_OF_CONDUCT.md) y [seguridad](SECURITY.md).

## Conecta con Gian Sandoval

**Gian Sandoval — Arquitecto Mobile**

[GitHub](https://github.com/GianSandoval5) · [LinkedIn](https://www.linkedin.com/in/giansandoval/) · [Web](https://giansandoval.com)

Si Ronda Par te sirve para tu próxima comunidad, te invito a dejar una ⭐ en el repositorio.
