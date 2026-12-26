import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

import 'support/weather_fakes.dart';

void main() {
  const offline = WeatherException(
    WeatherFailureReason.network,
    WeatherMessages.network,
  );

  blocTest<WeatherBloc, WeatherState>(
    'consulta correcta: carga y luego el clima',
    build: () => WeatherBloc(FakeWeatherRepository()),
    act: (bloc) => bloc.add(const WeatherRequested()),
    expect: () => [const WeatherLoading(), WeatherReady(cusco)],
  );

  blocTest<WeatherBloc, WeatherState>(
    'consulta fallida: carga y luego el motivo',
    build: () => WeatherBloc(FakeWeatherRepository(error: offline)),
    act: (bloc) => bloc.add(const WeatherRequested()),
    expect: () => const [
      WeatherLoading(),
      WeatherFailure(WeatherMessages.network, WeatherFailureReason.network),
    ],
  );

  final repository = FakeWeatherRepository(error: offline);
  blocTest<WeatherBloc, WeatherState>(
    'el reintento vuelve a llamar al repositorio',
    build: () => WeatherBloc(repository),
    act: (bloc) async {
      bloc.add(const WeatherRequested());
      await Future<void>.delayed(Duration.zero);
      repository.error = null;
      bloc.add(const WeatherRetryRequested());
    },
    skip: 3,
    expect: () => [WeatherReady(cusco)],
    verify: (_) => expect(repository.calls, 2),
  );
}
