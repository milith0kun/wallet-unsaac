import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/widgets/empty_state.dart';
import 'package:wallet_unsaac/features/secure/secure_service_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/color_seed_selector.dart';

const settingsSections = {
  'apariencia': 'Apariencia',
  'privacidad': 'Privacidad',
  'servicios': 'Servicios externos',
};

const _sectionDetails = {
  'apariencia': (Icons.palette_outlined, 'Tema claro u oscuro y color'),
  'privacidad': (Icons.lock_outline, 'Visibilidad de tus importes'),
  'servicios': (Icons.cloud_outlined, 'Comprobar el acceso con credencial'),
};

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ajustes')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final MapEntry(:key, :value) in settingsSections.entries)
          Card(
            child: ListTile(
              leading: Icon(_sectionDetails[key]!.$1),
              title: Text(value),
              subtitle: Text(_sectionDetails[key]!.$2),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.goNamed(
                AppRoutes.settingsSectionName,
                pathParameters: {'section': key},
              ),
            ),
          ),
      ],
    ),
  );
}

class SettingsSectionPage extends StatelessWidget {
  const SettingsSectionPage({super.key, required this.section});

  final String section;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(settingsSections[section] ?? 'Ajustes')),
    body: switch (section) {
      'apariencia' => const _Appearance(),
      'servicios' => ListView(
        padding: const EdgeInsets.all(16),
        children: const [SecureServiceCard()],
      ),
      'privacidad' => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.visibility_off_outlined),
              title: const Text('Ocultar importes'),
              subtitle: const Text('Reemplaza los montos por puntos.'),
              value: context.watch<PrivacyCubit>().state.hidden,
              onChanged: (_) => context.read<PrivacyCubit>().toggle(),
            ),
          ),
        ],
      ),
      _ => EmptyState(
        icon: Icons.help_outline_rounded,
        title: 'La sección «$section» no existe.',
        message: 'Vuelve a Ajustes y elige una de las disponibles.',
        action: FilledButton(
          onPressed: () => context.goNamed(AppRoutes.settingsName),
          child: const Text('Ir a Ajustes'),
        ),
      ),
    },
  );
}

class _Appearance extends StatelessWidget {
  const _Appearance();

  @override
  Widget build(BuildContext context) {
    final mode = switch (context.watch<ThemeCubit>().state.mode) {
      ThemeMode.light => 'claro',
      ThemeMode.dark => 'oscuro',
      ThemeMode.system => 'del sistema',
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Modo actual: $mode'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => context.read<ThemeCubit>().toggle(),
          icon: const Icon(Icons.brightness_6_outlined),
          label: const Text('Cambiar modo de tema'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => ColorSeedSelectorSheet.show(context),
          icon: const Icon(Icons.palette_outlined),
          label: const Text('Elegir color de énfasis'),
        ),
      ],
    );
  }
}
