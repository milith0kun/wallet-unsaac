# Wallet UNSAAC - Sesión 10: publicación y cierre

Desarrollo de Software II (IF616BIN), UNSAAC, 2026-II.

## Estado verificado
- flutter analyze: sin observaciones
- flutter test: 149 pruebas aprobadas

## Servicios externos
| Servicio | URL | Uso |
|---|---|---|
| Open-Meteo (CC BY 4.0) | https://api.open-meteo.com/v1/forecast | Clima de Cusco |
| ExchangeRate-API | https://open.er-api.com/v6/latest/USD | Precio del dólar |
| httpbin | https://httpbin.org/bearer | Servicio de prueba con credencial (no valida el valor) |

| Motivo | Mensaje | Reintento automático |
|---|---|---|
| Sin red | Sin conexión. Revisa tu red. | Sí |
| Tiempo agotado (8 s) | El servicio tardó demasiado en responder. | Sí |
| 500 o más | El servicio tiene problemas. Inténtalo más tarde. | Sí |
| 401 | La credencial falta o no es válida (401). | No |
| 403 | La credencial no tiene permiso (403). | No |
| 404 | No se encontró el recurso solicitado (404). | No |
| JSON inesperado | La respuesta del servicio no es válida. | No |

Se reintenta una sola vez y solo ante fallos pasajeros; después decide el usuario.
Sin red se muestra el último clima guardado, marcado como desactualizado.

Las direcciones y claves entran con `--dart-define` (`OPEN_METEO_BASE_URL`,
`OPEN_METEO_API_KEY`, `EXCHANGE_BASE_URL`, `SERVICE_URL`, `SERVICE_TOKEN`).

Servidor apagado: `flutter run --dart-define=OPEN_METEO_BASE_URL=https://host-invalido.example`.
La tarjeta muestra el error con «Reintentar» y la billetera sigue funcionando, porque
el clima tiene su propio bloc y repositorio.

## Panel
`DashboardCalculator` (dominio) filtra por tipo y fechas, suma en céntimos y entrega
indicadores, categorías, meses y saldo acumulado. La pantalla solo dibuja con
`fl_chart`. Sin filtro de tipo, el gráfico circular muestra egresos.
Incluye comparación de egresos con el mes anterior y exportación CSV al portapapeles
(solo categoría y total). El guion de la demo E3 está en `docs/guion_demo.md`.

## Calidad
- 149 pruebas unitarias y de widget; integración en `integration_test/app_test.dart`.
- Cobertura 80,7 %: [docs/cobertura.md](docs/cobertura.md)
- [Informe de rendimiento](docs/informe_rendimiento.md)
- [Checklist de seguridad y hallazgos](docs/seguridad.md)
- Reglas en el emulador: `cd rules_test && npm install && npm test`

## Publicación
    flutter build appbundle --release --obfuscate --split-debug-info=build/symbols

La firma se lee de `android/key.properties` (ver `key.properties.example`).
Entornos: `flutter run --flavor dev` (modo local) y `flutter run` (prod).

- [Publicación en Play](docs/publicacion.md) y [checklist](docs/checklist_publicacion.md)
- [Manual de usuario](docs/manual_usuario.md) y [manual técnico](docs/manual_tecnico.md)
- [Guion del video](docs/guion_video.md) y [póster](docs/poster.pdf)

Pendiente: cuenta de Play Console, pista interna, video y revisión por pares.

## Puesta en marcha
Probado con Flutter 3.41.4.

    flutter pub get
    flutter analyze
    flutter test
    flutter run

## Configuración de Firebase
1. Crear un proyecto en Firebase Console.
2. Registrar la app Android con el id pe.edu.unsaac.wallet_unsaac.
3. En Authentication > Sign-in method, habilitar Email/Password.
4. Ejecutar flutterfire configure para generar lib/firebase_options.dart.

google-services.json y las claves de firma no se versionan.

## Modo local
Sin configuración de Firebase la app usa un repositorio en memoria.
Cuenta de demostración: estudiante@unsaac.edu.pe / wallet123.
No es autenticación real y no guarda nada en disco.

## Errores y mensajes
| Código de Firebase | Mensaje |
|---|---|
| user-not-found, wrong-password, invalid-credential, user-disabled | Correo o contraseña incorrectos. |
| email-already-in-use | Ese correo ya está registrado. |
| weak-password | La contraseña es demasiado débil. |
| invalid-email | El correo no es válido. |
| operation-not-allowed | El acceso con correo no está habilitado. |
| network-request-failed | Sin conexión. Revisa tu red. |
| too-many-requests | Demasiados intentos. Espera. |
| otros | Ocurrió un error inesperado. |

## Modelo
users/{uid}/transactions/{txId}. El id es el del documento.

| Campo | Tipo | Restricción |
|---|---|---|
| title | string | 1 a 120 |
| category | string | hasta 60 |
| amount | number | mayor que 0 |
| type | string | income o expense |
| date | timestamp | fecha del movimiento |
| deletedAt | timestamp o null | borrado lógico |
| createdAt, updatedAt | timestamp | hora del servidor |
| createdBy | string | uid del autor, inmutable |

## Reglas, índice y caché
    firebase deploy --only firestore

| Operación | Dueño | Otro usuario |
|---|---|---|
| Leer o escribir | permitido | denegado |
| Datos inválidos, autoría o createdAt alterados | denegado | denegado |
| Eliminar | permitido | denegado |

- firestore.indexes.json declara un índice compuesto (type, date). Las consultas
  actuales (orden y rango por date) usan el índice automático de un campo.
- La caché local de Firestore está activa por defecto en Android: permite leer
  sin conexión y sincroniza al volver. No sustituye a las reglas ni al índice.
