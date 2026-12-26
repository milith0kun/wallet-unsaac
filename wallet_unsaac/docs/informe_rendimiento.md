# Informe de rendimiento del panel

## Qué se midió
1. El cálculo (`DashboardCalculator.build`) en la computadora:
   `flutter test --tags benchmark`, mediana de 25 ejecuciones.
2. Los cuadros en el emulador, en modo profile, con 5 000 movimientos:

       flutter drive --profile --no-dds --driver=test_driver/integration_test.dart --target=integration_test/perf_test.dart

## Causa
El cálculo creaba varios `DateTime` por movimiento para filtrar y agrupar.
Se cambiaron por claves numéricas (`dayKey`).

## Cálculo
| Movimientos | Antes | Después |
|---|---|---|
| 1 000 | 40,2 ms | 1,9 ms |
| 10 000 | 373,1 ms | 2,9 ms |

## Cuadros (87 en cada corrida)
| Medida | Antes | Después |
|---|---|---|
| Construcción, promedio | 2,9 ms | 1,8 ms |
| Construcción, percentil 90 | 11,4 ms | 3,7 ms |
| Construcción, percentil 99 | 23,6 ms | 10,7 ms |
| Construcción, peor | 24,8 ms | 16,0 ms |
| Fuera de presupuesto (construcción) | 4 | 0 |
| Rasterizado, promedio | 8,6 ms | 7,5 ms |
| Rasterizado, percentil 90 | 14,1 ms | 9,6 ms |
| Rasterizado, percentil 99 | 35,9 ms | 22,8 ms |
| Fuera de presupuesto (rasterizado) | 8 | 2 |

## Límites
Una sola corrida por versión y emulador con dibujo por software: sirve para
comparar, no como tiempo de un teléfono real. La corrección solo toca el cálculo,
así que parte de la diferencia de rasterizado puede ser variación del emulador.

## `compute`
No se usa: con 10 000 movimientos el cálculo tarda unos 3 ms en la computadora y
copiar la lista a otro hilo costaría más. Hay que volver a medir si la lista crece.
