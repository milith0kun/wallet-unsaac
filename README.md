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

| Sesión | Código | Informe |
|---|---|---|
| 1 | etiqueta `sesion-01-retos` | `informes/sesion-1/informe_wallet_unsaac.pdf` |
| 2 (D1) | etiqueta `sesion-02` | `informes/sesion-2/D1_Saire_Edmil_IF616BIN.pdf` |
| 3 (avance D2) | rama `sesion-03`, integrada en `main` | `informes/sesion-3/Avance_D2_Saire_Edmil_IF616BIN.pdf` |
| 4 (D2) | rama `sesion-04`, etiqueta `sesion-04` | `informes/sesion-4/D2_Saire_Edmil_IF616BIN.pdf` |
| 5 (base D3) | rama `sesion-05`, etiqueta `sesion-05` | `informes/sesion-5/Base_D3_Saire_Edmil_IF616BIN.pdf` |
| 6 (D3) | rama `sesion-06`, etiqueta `sesion-06` | `informes/sesion-6/D3_Saire_Edmil_IF616BIN.pdf` |
| 7 (base D4) | rama `sesion-07`, etiqueta `sesion-07` | `informes/sesion-7/Base_D4_Saire_Edmil_IF616BIN.pdf` |
| 8 (D4) | rama `sesion-08`, etiqueta `sesion-08` | `informes/sesion-8/D4_Saire_Edmil_IF616BIN.pdf` |
| 9 (D5) | rama `sesion-09`, etiqueta `sesion-09` | `informes/sesion-9/D5_Saire_Edmil_IF616BIN.pdf` |
| 10 (E4) | rama `sesion-10`, etiqueta `sesion-10` | `informes/sesion-10/E4_Saire_Edmil_IF616BIN.pdf` |

La documentación vigente (autenticación, configuración de Firebase y pruebas) está en [`wallet_unsaac/README.md`](wallet_unsaac/README.md).
`google-services.json` no se versiona y `lib/firebase_options.dart` es una plantilla: sin ellos la app compila y funciona en modo local (`estudiante@unsaac.edu.pe` / `wallet123`). `wallet_unsaac.apk` corresponde a la Sesión 10.
