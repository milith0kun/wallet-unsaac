# Publicación en Google Play

## Datos de la ficha
- **Nombre:** Wallet UNSAAC
- **Idioma:** español (Perú)
- **Tipo:** aplicación, gratuita
- **Categoría:** Finanzas
- **Descripción corta:** Anota tus ingresos y gastos y mira en qué se va tu dinero.
- **Descripción completa:**

  Wallet UNSAAC es una billetera para estudiantes. Registra ingresos y egresos por
  categoría, busca y filtra tus movimientos, recupera lo que borraste desde la
  papelera y revisa un panel con gráficas por categoría y por mes. También muestra
  el clima de Cusco y el precio del dólar. No mueve dinero real ni se conecta con
  bancos: es para llevar tus cuentas. Proyecto del curso Desarrollo de Software II
  de la UNSAAC.

- **Gráficos:** `docs/ficha/icono_512.png`, `docs/ficha/grafico_1024x500.png` y las
  capturas de la carpeta `docs/ficha`.
- **Correo de contacto:** completar al crear la ficha.

## Seguridad de los datos
| Dato | Para qué | Se comparte |
|---|---|---|
| Correo y nombre | Iniciar sesión y saludar | No |
| Movimientos (información financiera escrita por el usuario) | Funcionamiento | No |

La app no pide la ubicación: el clima usa las coordenadas fijas de Cusco, así que no
declaro ubicación (la guía la incluye en su tabla de ejemplo). Los datos viajan
cifrados (HTTPS y Firebase). Las consultas de clima y dólar no envían datos del
usuario.

## Clasificación de contenido
Sin violencia, apuestas, compras dentro de la app ni contenido generado por usuarios
visible para otros. Se espera una clasificación para todo público.

## Pasos en Play Console
1. Crear la app con los datos de arriba y aceptar las declaraciones.
2. Completar la ficha, la seguridad de los datos y la clasificación.
3. Pruebas > Prueba interna > Crear versión y subir `app-prod-release.aab`.
4. Agregar los correos de los testers y enviar el enlace.
5. Instalar desde Play y probar: acceso, un movimiento, clima y panel.

## Errores comunes
| Error | Causa | Solución |
|---|---|---|
| Keystore file not found | Ruta mal escrita | `storeFile` es relativa a `android/app/` |
| Version code already used | Se repitió el número | Subir el `+N` en `pubspec.yaml` |
| Firmado en modo debug | Falta `key.properties` | Crearlo y volver a compilar |
