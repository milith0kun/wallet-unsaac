# Wallet UNSAAC

Taller de la Sesión 1 (Desarrollo de Software II, UNSAAC, 2026-II): aplicación Android en Flutter con arquitectura por capas, patrón BLoC/Cubit, tema claro/oscuro persistente y Firebase, más los cuatro retos individuales.

- `wallet_unsaac/`: código fuente Flutter.
- `informes/sesion-N/`: informe de cada sesión.
- `wallet_unsaac.apk`: APK release.

```
cd wallet_unsaac
flutter pub get
flutter analyze
flutter test
flutter run
```

## Sesiones

| Sesión | Rama | Commit del código | Informe |
|---|---|---|---|
| 1 | [`sesion-01`](https://github.com/milith0kun/wallet-unsaac/tree/sesion-01) | [`2532a69`](https://github.com/milith0kun/wallet-unsaac/commit/2532a69) | [PDF](informes/sesion-1/informe_wallet_unsaac.pdf) |
| 2 (D1) | [`sesion-02`](https://github.com/milith0kun/wallet-unsaac/tree/sesion-02) | [`45e21d9`](https://github.com/milith0kun/wallet-unsaac/commit/45e21d9) | [PDF](informes/sesion-2/D1_Saire_Edmil_IF616BIN.pdf) |
| 3 (avance D2) | [`sesion-03`](https://github.com/milith0kun/wallet-unsaac/tree/sesion-03) | [`664bc3f`](https://github.com/milith0kun/wallet-unsaac/commit/664bc3f) | [PDF](informes/sesion-3/Avance_D2_Saire_Edmil_IF616BIN.pdf) |
| 4 (D2) | [`sesion-04`](https://github.com/milith0kun/wallet-unsaac/tree/sesion-04) | [`14f6e92`](https://github.com/milith0kun/wallet-unsaac/commit/14f6e92) | [PDF](informes/sesion-4/D2_Saire_Edmil_IF616BIN.pdf) |
| 5 (base D3) | [`sesion-05`](https://github.com/milith0kun/wallet-unsaac/tree/sesion-05) | [`82c98e3`](https://github.com/milith0kun/wallet-unsaac/commit/82c98e3) | [PDF](informes/sesion-5/Base_D3_Saire_Edmil_IF616BIN.pdf) |
| 6 (D3) | [`sesion-06`](https://github.com/milith0kun/wallet-unsaac/tree/sesion-06) | [`d120725`](https://github.com/milith0kun/wallet-unsaac/commit/d120725) | [PDF](informes/sesion-6/D3_Saire_Edmil_IF616BIN.pdf) |

La documentación vigente (autenticación, configuración de Firebase y pruebas) está en [`wallet_unsaac/README.md`](wallet_unsaac/README.md).
`google-services.json` no se versiona y `lib/firebase_options.dart` es una plantilla: sin ellos la app compila y funciona en modo local (`estudiante@unsaac.edu.pe` / `wallet123`). `wallet_unsaac.apk` corresponde a la Sesión 6.
