import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/privacy_cubit.dart';

class MovementDetailPage extends StatelessWidget {
  const MovementDetailPage({super.key, required this.id});

  final String id;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.goNamed(AppRoutes.homeName);

  @override
  Widget build(BuildContext context) {
    final data = context.watch<MovementsBloc>().state.data;
    final hidden = context.watch<PrivacyCubit>().state.hidden;
    final movement = data?.summary.movements
        .where((m) => m.id == id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del movimiento'),
        leading: BackButton(onPressed: () => _back(context)),
      ),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : movement == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se encontró el movimiento.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _back(context),
                    child: const Text('Volver'),
                  ),
                ],
              ),
            )
          : ListView(
              children: [
                for (final (label, value) in [
                  ('Título', movement.title),
                  ('Categoría', movement.category),
                  ('Tipo', movement.isIncome ? 'Ingreso' : 'Egreso'),
                  (
                    'Monto',
                    hidden ? '••••••' : MoneyFormat.soles(movement.amount),
                  ),
                  ('Fecha', MoneyFormat.formatShortDate(movement.date)),
                  ('Identificador', movement.id),
                ])
                  ListTile(title: Text(label), subtitle: Text(value)),
              ],
            ),
    );
  }
}
