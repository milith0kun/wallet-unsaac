/// Categorías sugeridas. Se guardan como texto: los movimientos antiguos con
/// otra categoría siguen siendo válidos.
const List<String> movementCategories = [
  'Alimentación',
  'Transporte',
  'Educación',
  'Servicios',
  'Vivienda',
  'Salud',
  'Ocio',
  'Compras',
  'Trabajo',
  'Beca',
  'Ingreso extra',
  'Otros',
];

/// Opciones del formulario: conserva [current] si no está en la lista.
List<String> categoryOptions(String? current) => [
  ...movementCategories,
  if (current != null &&
      current.isNotEmpty &&
      !movementCategories.contains(current))
    current,
];

/// Texto a mostrar cuando el movimiento no tiene categoría.
String categoryLabel(String category) =>
    category.trim().isEmpty ? 'Sin categoría' : category;
