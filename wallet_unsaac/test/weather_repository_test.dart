import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/core/network/api_client.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/open_meteo_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

final body = jsonEncode({
  'current': {
    'time': '2026-11-30T16:00',
    'temperature_2m': 17.5,
    'weather_code': 2,
    'wind_speed_10m': 6,
  },
});

void main() {
  var calls = 0;
  setUp(() => calls = 0);

  OpenMeteoWeatherRepository repository(
    Future<http.Response> Function(http.Request request) handler, {
    Duration timeout = const Duration(seconds: 1),
  }) => OpenMeteoWeatherRepository(
    client: ApiClient(
      client: MockClient((request) {
        calls++;
        return handler(request);
      }),
      timeout: timeout,
      retryDelay: Duration.zero,
    ),
  );

  Matcher failsWith(WeatherFailureReason reason) => throwsA(
    isA<WeatherException>().having((e) => e.reason, 'reason', reason),
  );

  test('200: arma el Weather y envía los parámetros de Cusco', () async {
    late Uri uri;
    final weather = await repository((request) async {
      uri = request.url;
      return http.Response(body, 200);
    }).fetchCurrentWeather();

    expect(weather.temperatureC, 17.5);
    expect(weather.condition, 'Parcialmente nublado');
    expect(uri.path, '/v1/forecast');
    expect(uri.queryParameters['latitude'], '-13.5319');
    expect(uri.queryParameters['timezone'], 'America/Lima');
  });

  test('500: reintenta una vez y luego informa', () async {
    final repo = repository((_) async => http.Response('', 500));
    await expectLater(
      repo.fetchCurrentWeather(),
      failsWith(WeatherFailureReason.server),
    );
    expect(calls, 2);
  });

  test('500 y luego 200: el reintento recupera la consulta', () async {
    final repo = repository(
      (_) async =>
          calls == 1 ? http.Response('', 503) : http.Response(body, 200),
    );
    expect((await repo.fetchCurrentWeather()).city, 'Cusco');
    expect(calls, 2);
  });

  for (final (status, reason) in const [
    (401, WeatherFailureReason.unauthorized),
    (403, WeatherFailureReason.forbidden),
    (404, WeatherFailureReason.notFound),
  ]) {
    test('$status: no se reintenta', () async {
      final repo = repository((_) async => http.Response('', status));
      await expectLater(repo.fetchCurrentWeather(), failsWith(reason));
      expect(calls, 1);
    });
  }

  for (final (name, text) in const [
    ('texto que no es JSON', '<html>'),
    ('sin el bloque current', '{}'),
    ('temperatura como texto', '{"current":{"temperature_2m":"17"}}'),
  ]) {
    test('respuesta inválida: $name', () async {
      final repo = repository((_) async => http.Response(text, 200));
      await expectLater(
        repo.fetchCurrentWeather(),
        failsWith(WeatherFailureReason.invalidResponse),
      );
    });
  }

  test('tiempo agotado', () async {
    final repo = repository(
      (_) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 10),
    );
    await expectLater(
      repo.fetchCurrentWeather(),
      failsWith(WeatherFailureReason.timeout),
    );
    expect(calls, 2);
  });

  test('sin red', () async {
    final repo = repository((_) => throw http.ClientException('sin red'));
    await expectLater(
      repo.fetchCurrentWeather(),
      failsWith(WeatherFailureReason.network),
    );
  });
}
