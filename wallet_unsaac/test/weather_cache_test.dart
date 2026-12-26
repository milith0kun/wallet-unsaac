import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/cached_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

import 'support/weather_fakes.dart';

void main() {
  const offline = WeatherException(
    WeatherFailureReason.network,
    WeatherMessages.network,
  );
  final savedAt = DateTime(2026, 11, 30, 16, 5);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  CachedWeatherRepository cache(FakeWeatherRepository inner) =>
      CachedWeatherRepository(inner, clock: () => savedAt);

  test('sin red devuelve el último dato marcado como antiguo', () async {
    final inner = FakeWeatherRepository();
    final repository = cache(inner);
    expect((await repository.fetchCurrentWeather()).isStale, isFalse);

    inner.error = offline;
    final old = await repository.fetchCurrentWeather();
    expect(old.cachedAt, savedAt);
    expect(old.temperatureC, cusco.temperatureC);
  });

  test('sin red y sin caché informa el error', () async {
    final repository = cache(FakeWeatherRepository(error: offline));
    await expectLater(
      repository.fetchCurrentWeather(),
      throwsA(isA<WeatherException>()),
    );
  });

  test('un 401 no se tapa con el dato guardado', () async {
    final inner = FakeWeatherRepository();
    final repository = cache(inner);
    await repository.fetchCurrentWeather();
    inner.error = const WeatherException(
      WeatherFailureReason.unauthorized,
      WeatherMessages.unauthorized,
    );
    await expectLater(
      repository.fetchCurrentWeather(),
      throwsA(isA<WeatherException>()),
    );
  });

  test('la caché no guarda credenciales', () async {
    await cache(FakeWeatherRepository()).fetchCurrentWeather();
    final preferences = await SharedPreferences.getInstance();
    final text = preferences.getString(CachedWeatherRepository.key)!;
    expect(text.toLowerCase(), isNot(contains('token')));
    expect(text.toLowerCase(), isNot(contains('authorization')));
  });
}
