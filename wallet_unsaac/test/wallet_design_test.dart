import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/config/backend_status.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/categories.dart';
import 'package:wallet_unsaac/features/wallet/presentation/utils/movement_groups.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/backend_status_card.dart';

import 'support/fake_auth.dart';
import 'support/fixtures.dart';
import 'support/pump_app.dart';

void main() {
  test('nombre corto: primer nombre o parte local del correo', () {
    const named = AuthUser(
      uid: '1',
      email: 'x@y.pe',
      displayName: ' Ana Ríos ',
    );
    expect(named.shortName, 'Ana');
    expect(user.shortName, 'a');
  });

  test('agrupa por día, de lo más reciente a lo más antiguo', () {
    expect(groupByDay([salary, bus]), [
      DateTime(2026, 11, 3),
      bus,
      DateTime(2026, 11, 2),
      salary,
    ]);
    final now = DateTime(2026, 3, 1, 10);
    expect(dayLabel(DateTime(2026, 3, 1), now), 'Hoy');
    expect(dayLabel(DateTime(2026, 2, 28), now), 'Ayer');
    expect(dayLabel(DateTime(2025, 9, 5), now), '5 de septiembre de 2025');
  });

  test('una categoría antigua se conserva entre las opciones', () {
    expect(categoryOptions('Viejo').last, 'Viejo');
    expect(categoryOptions('Beca'), movementCategories);
    expect(categoryOptions(null), movementCategories);
  });

  testWidgets('el aviso solo aparece en modo local', (tester) async {
    Future<void> pump(BackendStatus status) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BackendStatusCard(status: status)),
      ),
    );
    await pump(const BackendStatus.ready());
    expect(find.byType(Card), findsNothing);
    await pump(const BackendStatus.failed('detalle técnico'));
    expect(find.text('Modo local'), findsOneWidget);
    expect(find.textContaining('detalle técnico'), findsNothing);
  });

  testWidgets('saluda por nombre y el perfil no repite el correo', (
    tester,
  ) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    expect(find.text('Hola, a'), findsOneWidget);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text(user.email), findsOneWidget);
  });

  Future<InMemoryWalletRepository> openEditor(
    WidgetTester tester,
    String category,
  ) async {
    final repo = InMemoryWalletRepository(
      latency: Duration.zero,
      movements: [salary.copyWith(category: category)],
    );
    await pumpWallet(tester, FakeAuthRepository(initial: user), wallet: repo);
    await tester.tap(find.byTooltip('Opciones de Sueldo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    return repo;
  }

  Future<String> save(
    WidgetTester tester,
    InMemoryWalletRepository repo,
  ) async {
    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    return (await repo.loadSummary()).movements.single.category;
  }

  testWidgets('editar conserva una categoría desconocida', (tester) async {
    final repo = await openEditor(tester, 'Mascotas');
    expect(await save(tester, repo), 'Mascotas');
  });

  testWidgets('la categoría se elige de la lista', (tester) async {
    final repo = await openEditor(tester, '');
    await tester.tap(find.byKey(const Key('category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Educación').last);
    await tester.pumpAndSettle();
    expect(await save(tester, repo), 'Educación');
  });
}
