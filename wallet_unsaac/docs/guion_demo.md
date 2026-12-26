# Demo E3 (5 minutos)

| Parte | Tiempo | Qué muestro |
|---|---|---|
| Problema y usuario | 30 s | Un estudiante no sabe en qué se le va el dinero del mes. |
| Flujo principal | 2 min | Ingresar, registrar un egreso y ver cómo cambia el panel. |
| Arquitectura y datos | 1 min | Capas, bloc, Firestore por usuario, reglas, Open-Meteo y gráficas. |
| Pruebas y evidencias | 45 s | `flutter test`, capturas y prueba de reglas. |
| Brechas y plan | 45 s | Lo que falta y cuándo se cierra. |

**ODS:** 4 (educación de calidad) de forma indirecta: ayuda al estudiante a cuidar el
dinero con el que sostiene sus estudios. Se relaciona también con la educación
financiera del ODS 8.

## Brechas y plan de cierre
| Brecha | Cómo se cierra | Sesión |
|---|---|---|
| Faltan pruebas con dependencias simuladas y de integración | mocktail e integration_test | 9 |
| No se midió el rendimiento con muchos datos | Benchmark y modo profile | 9 |
| Reglas sin prueba automática | Emulador de Firestore | 9 |
| El paquete se firma con la clave de depuración | Keystore y AAB | 10 |
| No hay manuales, video ni póster | Carpeta docs | 10 |
