# Wallet UNSAAC - Sesión 4: navegación protegida con GoRouter

Desarrollo de Software II (IF616BIN), UNSAAC, 2026-II.

## Estado verificado
- flutter analyze: sin observaciones
- flutter test: 72 pruebas aprobadas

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

## Rutas
| Ruta | Acceso | Pantalla |
|---|---|---|
| /splash | público | espera de sesión |
| /login, /register | público | acceso y registro |
| /home, /profile, /settings | privado | pestañas (StatefulShellRoute) |
| /settings/:section | privado | apariencia o privacidad |
| /movement/:id | privado | detalle |
| otra | -- | página de error |

## Matriz de accesos
| Estado | Pública | Privada | Inexistente |
|---|---|---|---|
| Sin sesión | permitida | redirige a /login | error |
| Con sesión | redirige a /home | permitida | error |
| Sesión expirada | permitida | redirige a /login y avisa | error |

refreshListenable recibe GoRouterRefreshStream, que notifica en cada estado del
AuthBloc para reevaluar el guardián. go reemplaza la ubicación, push apila una
pantalla y pop vuelve atrás.

Enlace profundo (Android): wallet://app/movement/tx-001

    adb shell am start -a android.intent.action.VIEW -d wallet://app/movement/tx-001

go_router: se usa 17.5.0. La guía pide 18.1.3, que requiere Flutter 3.44.

## Pruebas de navegación (test/navigation_test.dart)
1. Sin sesión, /home redirige a /login.
2. Con sesión, /login redirige a /home.
3. Cerrar sesión desde el perfil vuelve al login.
4. El detalle lee el parámetro.
5. Una ruta inexistente muestra la página de error.

Los retos se prueban en test/navigation_challenges_test.dart.

## Lista de D2
- [x] Registro, acceso, cierre y sesión persistente
- [x] Rutas protegidas con redirect y refreshListenable
- [x] Navegación inferior, detalle y página de error
- [x] Cinco pruebas de navegación
- [x] README y sin credenciales
