/// Motivos por los que puede fallar una consulta a un servicio externo.
enum ApiFailureReason {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  server,
  invalidResponse,
  unknown;

  /// Solo tiene sentido repetir la petición ante fallos pasajeros.
  bool get isTransient => this == network || this == timeout || this == server;
}

class ApiException implements Exception {
  const ApiException(this.reason, this.message);

  final ApiFailureReason reason;
  final String message;

  @override
  String toString() => 'ApiException(${reason.name}): $message';
}

abstract final class ApiMessages {
  static const network = 'Sin conexión. Revisa tu red.';
  static const timeout = 'El servicio tardó demasiado en responder.';
  static const unauthorized = 'La credencial falta o no es válida (401).';
  static const forbidden = 'La credencial no tiene permiso (403).';
  static const notFound = 'No se encontró el recurso solicitado (404).';
  static const server = 'El servicio tiene problemas. Inténtalo más tarde.';
  static const invalidResponse = 'La respuesta del servicio no es válida.';
  static const unknown = 'No se pudo completar la consulta.';

  static String of(ApiFailureReason reason) => switch (reason) {
    ApiFailureReason.network => network,
    ApiFailureReason.timeout => timeout,
    ApiFailureReason.unauthorized => unauthorized,
    ApiFailureReason.forbidden => forbidden,
    ApiFailureReason.notFound => notFound,
    ApiFailureReason.server => server,
    ApiFailureReason.invalidResponse => invalidResponse,
    ApiFailureReason.unknown => unknown,
  };
}
