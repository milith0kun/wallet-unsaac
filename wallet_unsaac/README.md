# Wallet UNSAAC - Sesión 2: flujo BLoC y pruebas unitarias

Desarrollo de Software II (IF616BIN), UNSAAC, 2026-II.

## Estado verificado
- flutter analyze: sin observaciones
- flutter test: 30 pruebas aprobadas

## Puesta en marcha
Requiere Flutter 3.44 o superior.

    flutter pub get
    flutter analyze
    flutter test
    flutter run

## Configuración de Firebase
1. Crear un proyecto en Firebase Console.
2. Registrar la app Android con el id pe.edu.unsaac.wallet_unsaac.
3. Ejecutar flutterfire configure para generar lib/firebase_options.dart.

google-services.json y las claves de firma están en .gitignore y no se versionan.

## Estructura y regla de dependencia
    lib/core/                       tema, configuración, utilidades
    lib/features/wallet/domain/     entidades y contrato del repositorio
    lib/features/wallet/data/       repositorio en memoria
    lib/features/wallet/presentation/  blocs, cubits, páginas y widgets

presentation y data dependen de domain; domain no depende de ellas.

## Flujo BLoC
Eventos: MovementsStarted, MovementAdded, MovementUpdated, MovementRemoved,
MovementsCleared, MovementsFilterChanged.

Estados: MovementsInitial, MovementsLoading, MovementsReady (summary, isSaving,
filter), MovementsFailure (message, previous).

Decisiones:
- El saldo se calcula en el dominio (WalletSummary), no en la pantalla.
- Si falla un alta, edición o baja, MovementsFailure conserva los datos
  anteriores: la lista sigue visible y se muestra un SnackBar con Reintentar.
  La vista de error completa solo aparece si falla la carga inicial.
- El filtro es estado de presentación y se conserva al modificar la lista.

## Retos
1. Edición de movimientos (título y monto).
2. Indicador "Guardando..." al registrar.
3. Error visible y reintento.
4. Filtro por tipo con BlocSelector.

## Pruebas
| Archivo | Cubre |
|---|---|
| test/movements_bloc_test.dart | estado inicial, carga, alta, baja, limpieza, edición, errores, filtro |
| test/features/wallet/presentation/pages/ | saldo privado y SnackBar de error |
| test/features/wallet/presentation/cubits/ | privacidad |
| test/core/theme/ | tema y preferencias |
| test/movements_state_test.dart | igualdad de entidades y estados |

## Errores frecuentes
- ProviderNotFoundException: la prueba debe construir WalletApp.
- Firebase no configurado: la app funciona igual en modo local.

## Fuentes
- https://bloclibrary.dev/
- https://docs.flutter.dev/testing/overview
- https://firebase.google.com/docs/flutter/setup
