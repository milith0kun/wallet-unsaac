import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/core/network/api_client.dart';
import 'package:wallet_unsaac/core/network/api_exception.dart';
import 'package:wallet_unsaac/features/exchange/data/er_api_exchange_repository.dart';
import 'package:wallet_unsaac/features/exchange/domain/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/presentation/exchange_bloc.dart';

ErApiExchangeRepository repository(String body, [int status = 200]) =>
    ErApiExchangeRepository(
      client: ApiClient(
        client: MockClient((_) async => http.Response(body, status)),
        retryDelay: Duration.zero,
      ),
    );

final ok = jsonEncode({
  'result': 'success',
  'time_last_update_unix': 1795996800,
  'rates': {'PEN': 3.75},
});

void main() {
  test('lee el precio del dólar y convierte un saldo', () async {
    final rate = await repository(ok).fetchUsdRate();
    expect(rate.penPerUsd, 3.75);
    expect(rate.toUsd(75), 20);
  });

  test('una respuesta sin PEN es inválida', () async {
    await expectLater(
      repository('{"result":"success","rates":{}}').fetchUsdRate(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.reason,
          'reason',
          ApiFailureReason.invalidResponse,
        ),
      ),
    );
  });

  blocTest<ExchangeBloc, ExchangeState>(
    'el bloc informa el error del servicio',
    build: () => ExchangeBloc(repository('', 500)),
    act: (bloc) => bloc.add(const ExchangeRequested()),
    wait: const Duration(milliseconds: 50),
    expect: () => const [
      ExchangeLoading(),
      ExchangeFailure(ApiMessages.server),
    ],
  );

  blocTest<ExchangeBloc, ExchangeState>(
    'el bloc entrega el tipo de cambio',
    build: () => ExchangeBloc(repository(ok)),
    act: (bloc) => bloc.add(const ExchangeRequested()),
    wait: const Duration(milliseconds: 50),
    expect: () => [
      const ExchangeLoading(),
      ExchangeReady(
        ExchangeRate(
          penPerUsd: 3.75,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(1795996800000),
        ),
      ),
    ],
  );
}
