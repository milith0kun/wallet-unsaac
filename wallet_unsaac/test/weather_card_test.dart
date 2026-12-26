import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/widgets/weather_card.dart';

import 'support/weather_fakes.dart';

Future<void> pumpCard(WidgetTester tester, FakeWeatherRepository repository) =>
    tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => WeatherBloc(repository),
          child: const Scaffold(body: WeatherCard()),
        ),
      ),
    );

void main() {
  testWidgets('muestra el clima después de consultar', (tester) async {
    await pumpCard(tester, FakeWeatherRepository());
    await tester.tap(find.text('Consultar clima'));
    await tester.pumpAndSettle();
    expect(find.text('17.5 °C'), findsOneWidget);
    expect(find.textContaining('Parcialmente nublado'), findsOneWidget);
  });

  testWidgets('ante un error muestra el mensaje y permite reintentar', (
    tester,
  ) async {
    final repository = FakeWeatherRepository(
      error: const WeatherException(
        WeatherFailureReason.timeout,
        WeatherMessages.timeout,
      ),
    );
    await pumpCard(tester, repository);
    await tester.tap(find.text('Consultar clima'));
    await tester.pumpAndSettle();
    expect(find.text(WeatherMessages.timeout), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('17.5 °C'), findsOneWidget);
    expect(repository.calls, 2);
  });
}
