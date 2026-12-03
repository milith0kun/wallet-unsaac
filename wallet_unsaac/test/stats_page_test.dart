import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/stats/presentation/stats_page.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';

import 'support/fake_auth.dart';
import 'support/fixtures.dart';
import 'support/pump_app.dart';

/// Simula datos distintos según la cuenta activa.
class _SwitchingRepository extends InMemoryWalletRepository {
  _SwitchingRepository() : super(latency: Duration.zero, movements: []);

  WalletSummary current = WalletSummary(movements: [salary, bus]);

  @override
  Stream<WalletSummary> watchSummary() => Stream.value(current);
}

void main() {
  late MovementsBloc bloc;
  late PrivacyCubit privacy;

  Future<void> pumpPage(
    WidgetTester tester,
    WalletRepository wallet, {
    bool start = true,
  }) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    bloc = MovementsBloc(wallet);
    privacy = PrivacyCubit();
    addTearDown(() {
      bloc.close();
      privacy.close();
    });
    if (start) bloc.add(const MovementsStarted());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: privacy),
        ],
        child: MaterialApp(home: StatsPage(now: DateTime(2026, 11, 15))),
      ),
    );
  }

  testWidgets('muestra el estado de carga', (tester) async {
    await pumpPage(tester, repository(), start: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('muestra el estado vacío', (tester) async {
    await pumpPage(
      tester,
      InMemoryWalletRepository(latency: Duration.zero, movements: []),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Aún no hay movimientos'), findsOneWidget);
  });

  testWidgets('muestra el error y permite reintentar', (tester) async {
    await pumpPage(tester, FailingRepository());
    await tester.pumpAndSettle();
    expect(find.text(MovementsBloc.loadError), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text(MovementsBloc.loadError), findsOneWidget);
  });

  testWidgets('muestra totales y categorías del mes', (tester) async {
    await pumpPage(tester, repository());
    await tester.pumpAndSettle();
    expect(find.text('Noviembre 2026'), findsWidgets);
    expect(find.text('Transporte'), findsOneWidget);
    expect(find.textContaining('80.00'), findsOneWidget);
    // El segundo «Ingresos» es el botón del selector de tipo.
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate((w) => w is SegmentedButton),
        matching: find.text('Ingresos'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Trabajo'), findsOneWidget);
  });

  testWidgets('el selector cambia de mes dentro del rango', (tester) async {
    await pumpPage(
      tester,
      InMemoryWalletRepository(
        latency: Duration.zero,
        movements: [salary.copyWith(date: DateTime(2026, 10, 4))],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sin movimientos en este mes.'), findsOneWidget);
    await tester.tap(find.byTooltip('Mes anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Sin movimientos en este mes.'), findsNothing);
    final previous = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_left),
    );
    expect(previous.onPressed, isNull);
  });

  testWidgets('ocultar importes no deja ninguno visible', (tester) async {
    await pumpPage(tester, repository());
    await tester.pumpAndSettle();
    expect(find.textContaining('S/'), findsWidgets);
    privacy.hide();
    await tester.pumpAndSettle();
    expect(find.textContaining('S/'), findsNothing);
    expect(find.textContaining('••••••'), findsWidgets);
  });

  testWidgets('al cambiar de usuario no quedan datos anteriores', (
    tester,
  ) async {
    final wallet = _SwitchingRepository();
    await pumpPage(tester, wallet);
    await tester.pumpAndSettle();
    expect(find.text('Transporte'), findsOneWidget);

    wallet.current = const WalletSummary(movements: []);
    bloc
      ..add(const MovementsStopped())
      ..add(const MovementsStarted());
    await tester.pumpAndSettle();
    expect(find.text('Transporte'), findsNothing);
    expect(find.textContaining('Aún no hay movimientos'), findsOneWidget);
  });

  testWidgets('no desborda en una pantalla estrecha con texto grande', (
    tester,
  ) async {
    await pumpPage(tester, repository());
    tester.view.physicalSize = const Size(800, 4000);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('se llega desde la pestaña Resumen', (tester) async {
    await pumpWallet(tester, FakeAuthRepository(initial: user));
    await tester.tap(find.text('Resumen'));
    await tester.pumpAndSettle();
    expect(find.byType(StatsPage), findsOneWidget);
  });

  testWidgets('sin sesión, /stats pide acceso', (tester) async {
    await pumpWallet(tester, FakeAuthRepository());
    await go(tester, '/stats');
    expect(find.byType(StatsPage), findsNothing);
    expect(find.text('Ingresar'), findsOneWidget);
  });
}
