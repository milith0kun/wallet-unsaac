import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';

/// Guarda la última respuesta válida y la devuelve, marcada como antigua,
/// cuando el servicio no está disponible. Nunca guarda claves.
class CachedWeatherRepository implements WeatherRepository {
  CachedWeatherRepository(this.inner, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const key = 'weather_last';

  final WeatherRepository inner;
  final DateTime Function() _clock;

  @override
  Future<Weather> fetchCurrentWeather() async {
    try {
      final weather = await inner.fetchCurrentWeather();
      await _save(weather);
      return weather;
    } on WeatherException catch (error) {
      // Una credencial o una respuesta mala no se esconden con datos viejos.
      if (!error.reason.isTransient) rethrow;
      final last = await _load();
      if (last == null) rethrow;
      return last;
    }
  }

  Future<void> _save(Weather w) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      key,
      jsonEncode({
        'city': w.city,
        'temperature': w.temperatureC,
        'wind': w.windSpeedKmh,
        'code': w.weatherCode,
        'condition': w.condition,
        'observedAt': w.observedAt.toIso8601String(),
        'savedAt': _clock().toIso8601String(),
      }),
    );
  }

  Future<Weather?> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final text = preferences.getString(key);
    if (text == null) return null;
    try {
      final data = jsonDecode(text) as Map<String, dynamic>;
      return Weather(
        city: data['city'] as String,
        temperatureC: (data['temperature'] as num).toDouble(),
        windSpeedKmh: (data['wind'] as num).toDouble(),
        weatherCode: data['code'] as int,
        condition: data['condition'] as String,
        observedAt: DateTime.parse(data['observedAt'] as String),
      ).cached(DateTime.parse(data['savedAt'] as String));
    } on Object {
      return null; // Caché dañada: se trata como si no existiera.
    }
  }
}
