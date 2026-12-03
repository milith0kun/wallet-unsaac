import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/wallet/domain/categories.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/category_icons.dart';

/// Alta y edición. No conoce el bloc: devuelve el movimiento.
class MovementFormSheet extends StatefulWidget {
  const MovementFormSheet({super.key, this.movement, required this.type});

  /// Nulo cuando es un alta.
  final Movement? movement;
  final MovementType type;

  static Future<Movement?> show(
    BuildContext context, {
    Movement? movement,
    MovementType type = MovementType.expense,
  }) => showModalBottomSheet<Movement>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) =>
        MovementFormSheet(movement: movement, type: movement?.type ?? type),
  );

  @override
  State<MovementFormSheet> createState() => _MovementFormSheetState();
}

class _MovementFormSheetState extends State<MovementFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.movement?.title);
  late final _amount = TextEditingController(
    text: widget.movement?.amount.toStringAsFixed(2),
  );
  late String? _category = (widget.movement?.category ?? '').isEmpty
      ? null
      : widget.movement!.category;
  late MovementType _type = widget.type;
  late DateTime _date = widget.movement?.date ?? DateTime.now();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  double? _parse(String? text) =>
      double.tryParse((text ?? '').trim().replaceAll(',', '.'));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final title = _title.text.trim();
    final category = _category ?? '';
    final amount = _parse(_amount.text)!;
    Navigator.pop(
      context,
      widget.movement?.copyWith(
            title: title,
            category: category,
            amount: amount,
            type: _type,
            date: _date,
          ) ??
          Movement(
            id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
            title: title,
            category: category,
            amount: amount,
            type: _type,
            date: _date,
          ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.movement == null ? 'Nuevo movimiento' : 'Editar movimiento',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SegmentedButton<MovementType>(
            segments: const [
              ButtonSegment(value: MovementType.income, label: Text('Entrada')),
              ButtonSegment(value: MovementType.expense, label: Text('Salida')),
            ],
            selected: {_type},
            onSelectionChanged: (value) => setState(() => _type = value.first),
          ),
          TextFormField(
            controller: _title,
            maxLength: 120,
            decoration: const InputDecoration(labelText: 'Título'),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Escribe un título' : null,
          ),
          DropdownButtonFormField<String>(
            key: const Key('category'),
            initialValue: _category,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Categoría'),
            items: [
              for (final name in categoryOptions(widget.movement?.category))
                DropdownMenuItem(
                  value: name,
                  child: Row(
                    children: [
                      Icon(categoryIcon(name), size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(name, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ),
            ],
            onChanged: (value) => _category = value,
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
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event_outlined),
            label: Text('Fecha: ${MoneyFormat.formatShortDate(_date)}'),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: const Text('Guardar')),
        ],
      ),
    ),
  );
}
