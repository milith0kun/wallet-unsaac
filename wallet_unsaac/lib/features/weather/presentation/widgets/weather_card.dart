import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/core/widgets/service_card.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WeatherBloc>();
    return ServiceCard(
      icon: Icons.wb_cloudy_outlined,
      title: 'Clima en Cusco',
      child: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) => switch (state) {
          WeatherInitial() => Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonal(
              onPressed: () => bloc.add(const WeatherRequested()),
              child: const Text('Consultar clima'),
            ),
          ),
          WeatherLoading() => const ServiceLoading('Consultando el clima…'),
          WeatherReady(:final weather) => _Current(
            weather,
            onRefresh: () => bloc.add(const WeatherRetryRequested()),
          ),
          WeatherFailure(:final message) => ServiceError(
            message: message,
            onRetry: () => bloc.add(const WeatherRetryRequested()),
          ),
        },
      ),
    );
  }
}

class _Current extends StatelessWidget {
  const _Current(this.weather, {required this.onRefresh});

  final Weather weather;
  final VoidCallback onRefresh;

  static String _time(DateTime d) =>
      '${MoneyFormat.formatShortDate(d)} '
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${weather.temperatureC.toStringAsFixed(1)} °C',
          style: theme.textTheme.headlineMedium,
        ),
        Text(
          '${weather.condition} · viento '
          '${weather.windSpeedKmh.toStringAsFixed(1)} km/h',
        ),
        Text(
          'Observado: ${_time(weather.observedAt)}',
          style: theme.textTheme.bodySmall,
        ),
        if (weather.cachedAt case final savedAt?) ...[
          const SizedBox(height: 8),
          Chip(
            avatar: const Icon(Icons.history, size: 18),
            label: Text('Desactualizado: guardado ${_time(savedAt)}'),
          ),
        ],
        TextButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(weather.isStale ? 'Reintentar' : 'Actualizar'),
        ),
        Text(
          'Datos de Open-Meteo.com (CC BY 4.0)',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
