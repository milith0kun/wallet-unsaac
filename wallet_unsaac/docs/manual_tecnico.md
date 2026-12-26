# Manual técnico - Wallet UNSAAC

## Arquitectura
Cada función tiene su carpeta en `lib/features`, separada en `domain` (entidades y
contratos), `data` (Firestore y HTTP) y `presentation` (bloc, páginas y widgets).

| Carpeta | Contenido |
|---|---|
| auth | Acceso con Firebase Auth o en memoria |
| wallet | Movimientos en Firestore, CRUD y papelera |
| weather | Open-Meteo, caché de la última respuesta |
| exchange | Tipo de cambio de open.er-api.com |
| secure | Comprobación de un servicio con credencial |
| dashboard | Cálculo del panel y gráficas (fl_chart) |
| core | Rutas, tema, cliente HTTP y configuración |

Flujo: la pantalla envía un evento al bloc, el bloc llama al contrato del
repositorio y emite un estado. Las pantallas no conocen Firestore ni HTTP.

## Datos
`users/{uid}/transactions/{txId}` con título, categoría, monto, tipo, fecha,
`deletedAt`, `createdAt`, `updatedAt` y `createdBy`. Las reglas de `firestore.rules`
solo dejan que cada usuario lea y escriba lo suyo.

## Configuración
    flutter pub get
    flutterfire configure

Variables opcionales al compilar (`--dart-define`):

| Variable | Uso |
|---|---|
| OPEN_METEO_BASE_URL | URL del clima |
| OPEN_METEO_API_KEY | Clave, si el servicio la pidiera |
| EXCHANGE_BASE_URL | URL del tipo de cambio |
| SERVICE_URL, SERVICE_TOKEN | Servicio con credencial |

Las claves no se escriben en el código ni en el repositorio.

## Entornos
    flutter run --flavor dev     # modo local, datos de demostración
    flutter run                  # prod, contra Firebase

`dev` usa el id `pe.edu.unsaac.wallet_unsaac.dev` y no se conecta a la base real.

## Pruebas
    flutter analyze
    flutter test
    flutter test --coverage
    flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart
    cd rules_test && npm install && npm test

## Compilación
    flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
    flutter build apk --release --obfuscate --split-debug-info=build/symbols

La firma se toma de `android/key.properties` (ver `key.properties.example`). Sin ese
archivo se firma con la clave de depuración y el paquete no sirve para Play.
