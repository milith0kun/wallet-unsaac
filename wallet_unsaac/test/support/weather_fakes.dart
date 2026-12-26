import 'dart:async';

import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';

final cusco = Weather(
  city: 'Cusco',
  temperatureC: 17.5,
  windSpeedKmh: 6,
  weatherCode: 2,
  condition: 'Parcialmente nublado',
  observedAt: DateTime(2026, 11, 30, 16),
);

/// Falla mientras [error] no sea nulo.
class FakeWeatherRepository implements WeatherRepository {
  FakeWeatherRepository({this.error});

  Exception? error;
  int calls = 0;

  @override
  Future<Weather> fetchCurrentWeather() async {
    calls++;
    if (error != null) throw error!;
    return cusco;
  }
}
