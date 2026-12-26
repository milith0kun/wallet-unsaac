import 'package:wallet_unsaac/core/config/api_config.dart';
import 'package:wallet_unsaac/core/network/api_client.dart';
import 'package:wallet_unsaac/features/weather/data/open_meteo_mapper.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';

class OpenMeteoWeatherRepository implements WeatherRepository {
  OpenMeteoWeatherRepository({
    ApiClient? client,
    this.baseUrl = ApiConfig.openMeteoBaseUrl,
  }) : _client = client ?? ApiClient();

  final ApiClient _client;
  final String baseUrl;

  Uri get uri => Uri.parse(baseUrl).replace(
    path: '/v1/forecast',
    queryParameters: {
      'latitude': '${ApiConfig.cuscoLatitude}',
      'longitude': '${ApiConfig.cuscoLongitude}',
      'current': 'temperature_2m,weather_code,wind_speed_10m',
      'timezone': 'America/Lima',
    },
  );

  @override
  Future<Weather> fetchCurrentWeather() async {
    final json = await _client.getJson(uri, token: ApiConfig.openMeteoApiKey);
    return OpenMeteoMapper.fromJson(json, city: ApiConfig.cuscoName);
  }
}
