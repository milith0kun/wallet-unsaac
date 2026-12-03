# Wallet UNSAAC - Sesión 5: Cloud Firestore

Desarrollo de Software II (IF616BIN), UNSAAC, 2026-II.

## Estado verificado
- flutter analyze: sin observaciones
- flutter test: 79 pruebas aprobadas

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

## Integración contra Firebase
Requiere un emulador y la configuración real. Crea cuentas ficticias y las borra.

    flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/firestore_test.dart

## Retos
1. watchMonth(mes): rango de fechas ordenado. 2. Borrado lógico con softDelete.
3. Auditoría con createdAt, updatedAt y createdBy.

## Lista de D3 (base)
- [x] Colección por usuario, mapper y repositorio con snapshots()
- [x] Reglas publicadas y aislamiento probado con dos usuarios
- [x] Índice y caché documentados
