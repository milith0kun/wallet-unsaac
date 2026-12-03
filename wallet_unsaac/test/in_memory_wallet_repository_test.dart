import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

import 'support/fixtures.dart';

void main() {
  test('el stream emite el estado inicial y cada cambio', () async {
    final repo = repository();
    final sizes = <int>[];
    final subscription = repo.watchSummary().listen(
      (s) => sizes.add(s.movements.length),
    );
    await pumpEventQueue();
    await repo.softDelete('a');
    await pumpEventQueue();
    expect(sizes, [2, 1]);
    await subscription.cancel();
  });

  test('reto 1: watchMonth no trae otros meses y ordena', () async {
    final repo = repository();
    await repo.addMovement(
      Movement(
        id: 'dic',
        title: 'Diciembre',
        category: 'Otro',
        amount: 5,
        type: MovementType.income,
        date: DateTime(2026, 12),
      ),
    );
    final summary = await repo.watchMonth(DateTime(2026, 11)).first;
    expect(summary.movements.map((m) => m.id), ['b', 'a']);
  });

  test('reto 2: el borrado lógico oculta sin destruir', () async {
    final repo = repository();
    final summary = await repo.softDelete('a');
    expect(summary.movements.map((m) => m.id), ['b']);
    // Sigue existiendo: se puede actualizar por su id.
    final restored = await repo.updateMovement(salary);
    expect(restored.movements.map((m) => m.id), ['a', 'b']);
  });
}
