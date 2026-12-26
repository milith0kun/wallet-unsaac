import 'package:wallet_unsaac/core/config/api_config.dart';
import 'package:wallet_unsaac/core/network/api_client.dart';
import 'package:wallet_unsaac/core/network/api_exception.dart';
import 'package:wallet_unsaac/features/exchange/domain/exchange_rate.dart';

abstract final class ErApiMapper {
  static ExchangeRate fromJson(Map<String, dynamic> json) {
    final rates = json['rates'];
    final pen = rates is Map<String, dynamic> ? rates['PEN'] : null;
    final updated = json['time_last_update_unix'];
    if (json['result'] != 'success' ||
        pen is! num ||
        pen <= 0 ||
        updated is! int) {
      throw const ApiException(
        ApiFailureReason.invalidResponse,
        ApiMessages.invalidResponse,
      );
    }
    return ExchangeRate(
      penPerUsd: pen.toDouble(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updated * 1000),
    );
  }
}

class ErApiExchangeRepository implements ExchangeRepository {
  ErApiExchangeRepository({
    ApiClient? client,
    this.baseUrl = ApiConfig.exchangeBaseUrl,
  }) : _client = client ?? ApiClient();

  final ApiClient _client;
  final String baseUrl;

  @override
  Future<ExchangeRate> fetchUsdRate() async => ErApiMapper.fromJson(
    await _client.getJson(Uri.parse(baseUrl).replace(path: '/v6/latest/USD')),
  );
}
