import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';

abstract interface class WeatherRepository {
  /// Lanza WeatherException si no se puede obtener el clima.
  Future<Weather> fetchCurrentWeather();
}
