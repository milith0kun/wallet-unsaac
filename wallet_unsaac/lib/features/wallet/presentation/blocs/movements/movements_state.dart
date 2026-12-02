import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// El filtro es estado de presentación, no del dominio.
enum MovementFilter { all, income, expense }

sealed class MovementsState extends Equatable {
  const MovementsState();
  @override
  List<Object?> get props => const [];
}

final class MovementsInitial extends MovementsState {
  const MovementsInitial();
}

final class MovementsLoading extends MovementsState {
  const MovementsLoading();
}

final class MovementsReady extends MovementsState {
  const MovementsReady(
    this.summary, {
    this.isSaving = false,
    this.filter = MovementFilter.all,
  });

  final WalletSummary summary;
  final bool isSaving;
  final MovementFilter filter;

  List<Movement> get visibleMovements => switch (filter) {
    MovementFilter.all => summary.movements,
    MovementFilter.income =>
      summary.movements.where((m) => m.isIncome).toList(),
    MovementFilter.expense =>
      summary.movements.where((m) => !m.isIncome).toList(),
  };

  MovementsReady copyWith({
    WalletSummary? summary,
    bool? isSaving,
    MovementFilter? filter,
  }) => MovementsReady(
    summary ?? this.summary,
    isSaving: isSaving ?? this.isSaving,
    filter: filter ?? this.filter,
  );

  @override
  List<Object?> get props => [summary, isSaving, filter];
}

/// [previous] es nulo si falló la carga inicial. Si falló un cambio, conserva
/// la lista para que el usuario no pierda el contexto.
final class MovementsFailure extends MovementsState {
  const MovementsFailure(this.message, {this.previous});

  final String message;
  final MovementsReady? previous;

  @override
  List<Object?> get props => [message, previous];
}

extension MovementsStateData on MovementsState {
  /// Datos que se pueden mostrar, o nulo si todavía no hay.
  MovementsReady? get data => switch (this) {
    final MovementsReady ready => ready,
    MovementsFailure(:final previous) => previous,
    MovementsInitial() || MovementsLoading() => null,
  };
}
