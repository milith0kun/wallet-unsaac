# Cobertura

    flutter test --coverage --exclude-tags benchmark

148 pruebas. El reporte queda en `coverage/lcov.info`.

| Carpeta | Líneas cubiertas | Total | % |
|---|---|---|---|
| features/secure | 29 | 29 | 100,0 |
| app.dart | 88 | 95 | 92,6 |
| features/weather | 134 | 146 | 91,8 |
| features/dashboard | 344 | 383 | 89,8 |
| core | 241 | 269 | 89,6 |
| features/wallet | 640 | 850 | 75,3 |
| features/exchange | 49 | 66 | 74,2 |
| features/auth | 241 | 342 | 70,5 |
| features/settings | 28 | 44 | 63,6 |
| **Total** | **1794** | **2224** | **80,7** |

## Lo que queda fuera
- `firestore_wallet_repository.dart` y `firebase_auth_repository.dart` (0 %): hablan con
  Firebase. Se comprueban en el emulador con `crud_test.dart` y con las pruebas de
  reglas, que no suman en este reporte.
- `color_seed_selector.dart`: es un selector visual de color; no vale la pena perseguirlo.

La cobertura dice qué líneas se ejecutaron, no que el comportamiento sea correcto.
