import 'package:equatable/equatable.dart';

/// Clima actual de una ciudad, ya normalizado para el dominio.
class Weather extends Equatable {
  const Weather({
    required this.city,
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.condition,
    required this.observedAt,
    this.cachedAt,
  });

  final String city;
  final double temperatureC;
  final double windSpeedKmh;
  final int weatherCode;
  final String condition;
  final DateTime observedAt;

  /// Solo tiene valor si el dato salió de la caché.
  final DateTime? cachedAt;

  bool get isStale => cachedAt != null;

  Weather cached(DateTime at) => Weather(
    city: city,
    temperatureC: temperatureC,
    windSpeedKmh: windSpeedKmh,
    weatherCode: weatherCode,
    condition: condition,
    observedAt: observedAt,
    cachedAt: at,
  );

  @override
  List<Object?> get props => [
    city,
    temperatureC,
    windSpeedKmh,
    weatherCode,
    condition,
    observedAt,
    cachedAt,
  ];
}
