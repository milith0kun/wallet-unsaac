import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/color_seed_selector.dart';

const settingsSections = {
  'apariencia': 'Apariencia',
  'privacidad': 'Privacidad',
};

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ajustes')),
    body: ListView(
      children: [
        for (final MapEntry(:key, :value) in settingsSections.entries)
          ListTile(
            title: Text(value),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.goNamed(
              AppRoutes.settingsSectionName,
              pathParameters: {'section': key},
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
    body: Center(
      child: switch (section) {
        'apariencia' => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => context.read<ThemeCubit>().toggle(),
              child: const Text('Cambiar modo de tema'),
            ),
            TextButton(
              onPressed: () => ColorSeedSelectorSheet.show(context),
              child: const Text('Elegir color de énfasis'),
            ),
          ],
        ),
        'privacidad' => SwitchListTile(
          title: const Text('Ocultar importes'),
          value: context.watch<PrivacyCubit>().state.hidden,
          onChanged: (_) => context.read<PrivacyCubit>().toggle(),
        ),
        _ => Text('La sección «$section» no existe.'),
      },
    ),
  );
}
