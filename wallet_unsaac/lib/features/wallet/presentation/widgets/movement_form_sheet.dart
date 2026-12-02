import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Formulario mínimo de edición: título y monto.
class MovementFormSheet extends StatefulWidget {
  const MovementFormSheet({super.key, required this.movement});

  final Movement movement;

  static Future<Movement?> show(BuildContext context, Movement movement) =>
      showModalBottomSheet<Movement>(
        context: context,
        isScrollControlled: true,
        builder: (_) => MovementFormSheet(movement: movement),
      );

  @override
  State<MovementFormSheet> createState() => _MovementFormSheetState();
}

class _MovementFormSheetState extends State<MovementFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.movement.title);
  late final _amount = TextEditingController(
    text: widget.movement.amount.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  double? _parse(String? text) =>
      double.tryParse((text ?? '').trim().replaceAll(',', '.'));

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      widget.movement.copyWith(
        title: _title.text.trim(),
        amount: _parse(_amount.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Editar movimiento',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Título'),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Escribe un título' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _amount,
            decoration: const InputDecoration(labelText: 'Monto (S/)'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final value = _parse(v);
              return value == null || !value.isFinite || value <= 0
                  ? 'Ingresa un monto mayor que cero'
                  : null;
            },
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: const Text('Guardar')),
        ],
      ),
    ),
  );
}
