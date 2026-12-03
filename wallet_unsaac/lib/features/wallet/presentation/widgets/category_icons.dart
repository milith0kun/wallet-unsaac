import 'package:flutter/material.dart';

const Map<String, IconData> _categoryIcons = {
  'Alimentación': Icons.restaurant_outlined,
  'Transporte': Icons.directions_bus_outlined,
  'Educación': Icons.school_outlined,
  'Servicios': Icons.receipt_outlined,
  'Vivienda': Icons.home_outlined,
  'Salud': Icons.favorite_outline,
  'Ocio': Icons.sports_esports_outlined,
  'Compras': Icons.shopping_bag_outlined,
  'Trabajo': Icons.work_outline,
  'Beca': Icons.workspace_premium_outlined,
  'Ingreso extra': Icons.savings_outlined,
  'Otros': Icons.category_outlined,
};

/// Las categorías desconocidas usan una etiqueta genérica.
IconData categoryIcon(String category) =>
    _categoryIcons[category] ?? Icons.label_outline;
