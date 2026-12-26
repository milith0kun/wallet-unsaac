import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/core/widgets/service_card.dart';
import 'package:wallet_unsaac/features/exchange/presentation/exchange_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';

class ExchangeCard extends StatelessWidget {
  const ExchangeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ExchangeBloc>();
    void request() => bloc.add(const ExchangeRequested());
    final hidden = context.select<PrivacyCubit, bool>((c) => c.state.hidden);
    final balance = context.select<MovementsBloc, double>(
      (b) => b.state.data?.summary.balance ?? 0,
    );
    return ServiceCard(
      icon: Icons.currency_exchange,
      title: 'Tipo de cambio',
      child: BlocBuilder<ExchangeBloc, ExchangeState>(
        builder: (context, state) => switch (state) {
          ExchangeInitial() => Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonal(
              onPressed: request,
              child: const Text('Consultar dólar'),
            ),
          ),
          ExchangeLoading() => const ServiceLoading('Consultando el dólar…'),
          ExchangeFailure(:final message) => ServiceError(
            message: message,
            onRetry: request,
          ),
          ExchangeReady(:final rate) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1 US\$ = S/ ${rate.penPerUsd.toStringAsFixed(3)}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                hidden
                    ? 'Tu saldo en dólares: ••••••'
                    : 'Tu saldo en dólares: '
                          'US\$ ${rate.toUsd(balance).toStringAsFixed(2)}',
              ),
              Text(
                'Actualizado: ${MoneyFormat.formatShortDate(rate.updatedAt)} · '
                'Rates By Exchange Rate API',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              TextButton.icon(
                onPressed: request,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Actualizar'),
              ),
            ],
          ),
        },
      ),
    );
  }
}
