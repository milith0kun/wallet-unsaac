import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';

import 'support/dashboard_fixtures.dart';
import 'support/fixtures.dart';

Future<PrivacyCubit> pumpPage(
  WidgetTester tester,
  InMemoryWalletRepository repository,
) async {
  tester.view.physicalSize = const Size(1080, 6000);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final privacy = PrivacyCubit();
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              MovementsBloc(repository)..add(const MovementsStarted()),
        ),
        BlocProvider.value(value: privacy),
      ],
      child: MaterialApp(home: DashboardPage(now: DateTime(2026, 11, 30))),
    ),
  );
  await tester.pumpAndSettle();
  return privacy;
}

InMemoryWalletRepository data() => InMemoryWalletRepository(
  latency: Duration.zero,
  movements: sample.movements,
);

void main() {
  testWidgets('muestra indicadores y las tres gráficas', (tester) async {
    await pumpPage(tester, data());
    expect(find.text('S/ 1,000.00'), findsWidgets);
    expect(find.text('S/ 749.70'), findsOneWidget);
    expect(find.byType(PieChart), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
  });

  testWidgets('el filtro de egresos cambia los indicadores', (tester) async {
    await pumpPage(tester, data());
    await tester.tap(find.text('Egresos').first);
    await tester.pumpAndSettle();
    expect(find.text('S/ -250.30'), findsNothing);
    expect(find.text('- S/ 250.30'), findsOneWidget);
    expect(find.text('S/ 1,000.00'), findsNothing);
  });

  testWidgets('el período «Este mes» recalcula', (tester) async {
    await pumpPage(tester, data());
    await tester.tap(find.text('Este mes'));
    await tester.pumpAndSettle();
    expect(find.text('S/ 849.80'), findsOneWidget);
  });

  testWidgets('estado vacío', (tester) async {
    await pumpPage(
      tester,
      InMemoryWalletRepository(latency: Duration.zero, movements: []),
    );
    expect(find.text('No hay movimientos para este filtro.'), findsOneWidget);
    expect(find.byType(PieChart), findsNothing);
  });

  testWidgets('estado de error con reintento', (tester) async {
    await pumpPage(tester, FailingRepository());
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('ocultar importes no deja ninguno visible', (tester) async {
    final privacy = await pumpPage(tester, data());
    privacy.hide();
    await tester.pumpAndSettle();
    expect(find.textContaining('S/'), findsNothing);
  });

  testWidgets('reto 2: avisa la variación de egresos', (tester) async {
    await pumpPage(tester, data());
    expect(find.text('50.0 % más que el mes anterior.'), findsOneWidget);
  });

  testWidgets('reto 3: copia el CSV al portapapeles', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpPage(tester, data());
    await tester.tap(find.text('Copiar resumen CSV'));
    await tester.pumpAndSettle();
    expect(copied, 'categoria,total\nComida,200.20\nTransporte,50.10');
  });
}
