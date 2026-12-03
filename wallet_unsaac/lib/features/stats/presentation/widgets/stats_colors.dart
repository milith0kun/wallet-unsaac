import 'package:flutter/material.dart';

/// Par azul/naranja: se distingue con daltonismo y no depende del color de
/// énfasis elegido.
Color incomeColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF3987E5)
    : const Color(0xFF2A78D6);

Color expenseColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFD95926)
    : const Color(0xFFEB6834);

const hiddenAmount = '••••••';
