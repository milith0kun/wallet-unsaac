import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

import 'support.dart';

Future<void> addSamples() async {
  final repo = FirestoreWalletRepository();
  final now = DateTime.now();
  Future<void> add(
    String id,
    String title,
    String category,
    double amount, [
    MovementType type = MovementType.expense,
  ]) => repo.addMovement(
    Movement(
      id: id,
      title: title,
      category: category,
      amount: amount,
      type: type,
      date: now,
    ),
  );
  await add('a1', 'Beca de comedor', 'Beca', 450, MovementType.income);
  await add('a2', 'Almuerzo', 'Alimentación', 12.5);
  await add('a3', 'Pasajes', 'Transporte', 8);
}

/// Desplaza la billetera hasta que la tarjeta quede entera a la vista.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await Scrollable.ensureVisible(
    finder.evaluate().first,
    alignment: 0.45,
  );
  await tester.pump(const Duration(milliseconds: 600));
}

/// El corte de red lo hace el equipo con adb al leer esta marca.
Future<void> network(WidgetTester tester, {required bool on}) async {
  debugPrint(on ? 'RED_ENCENDER' : 'RED_APAGAR');
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapAndWait(
  WidgetTester tester,
  String button,
  Finder result,
) async {
  await tapText(tester, button);
  await waitFor(tester, result);
}
