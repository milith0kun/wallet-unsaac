import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:wallet_unsaac/core/network/api_exception.dart';

/// GET de un JSON con tiempo límite, reintento y errores clasificados. Lo usan
/// todos los servicios externos para no repetir este manejo.
class ApiClient {
  ApiClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
    this.retries = 1,
    this.retryDelay = const Duration(milliseconds: 500),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  /// Reintentos automáticos; después decide el usuario.
  final int retries;
  final Duration retryDelay;

  Future<Map<String, dynamic>> getJson(Uri uri, {String token = ''}) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await _get(uri, token);
      } on ApiException catch (error) {
        if (!error.reason.isTransient || attempt >= retries) rethrow;
        await Future<void>.delayed(retryDelay);
      }
    }
  }

  Future<Map<String, dynamic>> _get(Uri uri, String token) async {
    try {
      final response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _statusError(response.statusCode);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(
          ApiFailureReason.invalidResponse,
          ApiMessages.invalidResponse,
        );
      }
      return decoded;
    } on TimeoutException {
      throw const ApiException(ApiFailureReason.timeout, ApiMessages.timeout);
    } on http.ClientException {
      throw const ApiException(ApiFailureReason.network, ApiMessages.network);
    } on FormatException {
      throw const ApiException(
        ApiFailureReason.invalidResponse,
        ApiMessages.invalidResponse,
      );
    }
  }

  ApiException _statusError(int status) => switch (status) {
    401 => const ApiException(
      ApiFailureReason.unauthorized,
      ApiMessages.unauthorized,
    ),
    403 => const ApiException(
      ApiFailureReason.forbidden,
      ApiMessages.forbidden,
    ),
    404 => const ApiException(ApiFailureReason.notFound, ApiMessages.notFound),
    >= 500 => const ApiException(ApiFailureReason.server, ApiMessages.server),
    _ => ApiException(
      ApiFailureReason.unknown,
      '${ApiMessages.unknown} (HTTP $status)',
    ),
  };
}
