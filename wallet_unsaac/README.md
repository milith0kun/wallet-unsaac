# Wallet UNSAAC - Sesión 3: autenticación con Firebase y AuthBloc

Desarrollo de Software II (IF616BIN), UNSAAC, 2026-II. Avance de D2.

## Estado verificado
- flutter analyze: sin observaciones
- flutter test: 60 pruebas aprobadas (sin conexión a Firebase)
- Prueba manual contra Firebase: registro, sesión persistente, nombre, cierre,
  contraseña incorrecta y recuperación de contraseña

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

## Estructura
    lib/core/                  tema, configuración, utilidades
    lib/features/auth/         domain, data, presentation
    lib/features/wallet/       domain, data, presentation

## Retos
1. Recuperación de contraseña con mensaje genérico.
2. Nombre para mostrar. Un nombre vacío no se guarda y se avisa.
3. Distinción entre cierre voluntario y sesión expirada. El token no se guarda
   en la app: lo administra el SDK de Firebase.

## Pruebas
| Archivo | Cubre |
|---|---|
| test/auth_bloc_test.dart | sesión, acceso, registro, cierre y retos |
| test/auth_widget_test.dart | formularios e integración |
| test/auth_validators_test.dart | validaciones |
| test/auth_error_mapper_test.dart | traducción de errores |
| test/movements_bloc_test.dart y otras | billetera (sesiones anteriores) |

## Lista de D2 parcial
- [x] Registro, acceso y cierre
- [x] Sesión persistente
- [x] AuthGate decide la pantalla
- [x] Mensajes comprensibles
- [x] Pruebas del bloc y de widget
- [x] analyze y test en verde
- [x] README sin credenciales
- [ ] Rutas protegidas y pruebas de navegación (Sesión 4)
