import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

import 'support/weather_fakes.dart';

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherRepository repository;
  setUp(() => repository = MockWeatherRepository());

  blocTest<WeatherBloc, WeatherState>(
    'respuesta correcta',
    setUp: () => when(
      () => repository.fetchCurrentWeather(),
    ).thenAnswer((_) async => cusco),
    build: () => WeatherBloc(repository),
    act: (bloc) => bloc.add(const WeatherRequested()),
    expect: () => [const WeatherLoading(), WeatherReady(cusco)],
    verify: (_) => verify(() => repository.fetchCurrentWeather()).called(1),
  );

  blocTest<WeatherBloc, WeatherState>(
    'tiempo agotado',
    setUp: () => when(() => repository.fetchCurrentWeather()).thenThrow(
      const WeatherException(
        WeatherFailureReason.timeout,
        WeatherMessages.timeout,
      ),
    ),
    build: () => WeatherBloc(repository),
    act: (bloc) => bloc.add(const WeatherRequested()),
    expect: () => const [
      WeatherLoading(),
      WeatherFailure(WeatherMessages.timeout, WeatherFailureReason.timeout),
    ],
  );
}
