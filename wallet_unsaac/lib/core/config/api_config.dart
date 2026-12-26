/// Direcciones y claves de los servicios externos. Se pueden cambiar al
/// compilar con --dart-define, así ninguna clave queda escrita en el código.
abstract final class ApiConfig {
  static const openMeteoBaseUrl = String.fromEnvironment(
    'OPEN_METEO_BASE_URL',
    defaultValue: 'https://api.open-meteo.com',
  );
  static const openMeteoApiKey = String.fromEnvironment('OPEN_METEO_API_KEY');

  static const exchangeBaseUrl = String.fromEnvironment(
    'EXCHANGE_BASE_URL',
    defaultValue: 'https://open.er-api.com',
  );

  /// Servicio de prueba que exige la cabecera Authorization.
  static const serviceUrl = String.fromEnvironment(
    'SERVICE_URL',
    defaultValue: 'https://httpbin.org/bearer',
  );
  static const serviceToken = String.fromEnvironment('SERVICE_TOKEN');

  static const cuscoName = 'Cusco';
  static const cuscoLatitude = -13.5319;
  static const cuscoLongitude = -71.9675;
}
