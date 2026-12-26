# Revisión de seguridad

## Checklist
| N.º | Punto | Resultado |
|---|---|---|
| 1 | Reglas publicadas, no en modo de prueba | Cumple: exigen sesión y dueño |
| 2 | Aislamiento por uid | Cumple: probado en `rules_test` |
| 3 | Validación de campos en las reglas | Cumple: importe, tipo, título y campos extra |
| 4 | Claves de servicios con `--dart-define` | Cumple |
| 5 | Sin tokens en logs ni capturas | Cumple: la credencial no se muestra |
| 6 | `.gitignore` cubre credenciales y firma | Cumple |
| 7 | Sin secretos en el historial | **No cumple** (ver hallazgo 1) |
| 8 | Ofuscación en release | Documentada |

## Reglas
    cd rules_test
    npm install
    npm test

Requiere Node, Java 21 y Firebase CLI. Corre en el emulador (`demo-wallet`), sin tocar
producción. Son 11 pruebas: lectura propia y ajena, sin sesión, escritura en otra
cuenta, seis datos inválidos y cambio de autor. Antes esto solo lo comprobaba a mano
con `integration_test/rules.dart` contra el proyecto real.

## Escaneo de secretos
    gitleaks git . --log-opts="--all" --redact

gitleaks 8.30.1, 33 commits, 3 avisos:

| Archivo | Commit | Valoración |
|---|---|---|
| android/app/google-services.json | b37b862 | Clave de API de Firebase en el historial |
| lib/firebase_options.dart | b37b862 | La misma clave |
| integration_test/support.dart | 14f6e92 | Falso positivo: contraseña de las cuentas de prueba |

## Hallazgos priorizados
1. **Media.** La clave de API de Firebase está en el historial del repositorio público y
   en la rama `sesion-01`. No da acceso a los datos por sí sola (mandan las reglas),
   pero conviene restringirla en Google Cloud al paquete y la huella de la app, y
   después retirarla del historial.
2. **Media.** No se puede eliminar la cuenta desde la app; Google Play lo exige.
3. **Baja.** No hay App Check: cualquiera con la clave puede intentar registrarse.

## Ofuscación
    flutter build appbundle --release --obfuscate --split-debug-info=build/symbols

Los símbolos de `build/symbols` no se suben al repositorio y se guardan junto a cada
versión para leer los errores. La ofuscación no reemplaza a las reglas.
