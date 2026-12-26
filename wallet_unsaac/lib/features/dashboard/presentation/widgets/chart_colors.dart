import 'package:flutter/material.dart';

Color incomeColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF7FD6A3)
    : const Color(0xFF1F7A4D);

Color expenseColor(BuildContext context) => Theme.of(context).colorScheme.error;

/// Colores de los sectores a partir del color de énfasis elegido.
List<Color> categoryColors(BuildContext context, int count) {
  final scheme = Theme.of(context).colorScheme;
  final base = HSLColor.fromColor(scheme.primary);
  final light = scheme.brightness == Brightness.dark ? 0.62 : 0.40;
  return [
    for (var i = 0; i < count; i++)
      base
          .withHue((base.hue + i * 137.5) % 360)
          .withSaturation(0.55)
          .withLightness(light)
          .toColor(),
  ];
}
