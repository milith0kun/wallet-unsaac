import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

sealed class MovementsEvent extends Equatable {
  const MovementsEvent();
  @override
  List<Object?> get props => const [];
}

/// Controla la suscripción a los datos del usuario actual.
sealed class MovementsSessionEvent extends MovementsEvent {
  const MovementsSessionEvent();
}

final class MovementsStarted extends MovementsSessionEvent {
  const MovementsStarted();
}

final class MovementsStopped extends MovementsSessionEvent {
  const MovementsStopped();
}

final class MovementAdded extends MovementsEvent {
  const MovementAdded(this.movement);
  final Movement movement;
  @override
  List<Object?> get props => [movement];
}

final class MovementUpdated extends MovementsEvent {
  const MovementUpdated(this.movement);
  final Movement movement;
  @override
  List<Object?> get props => [movement];
}

final class MovementRemoved extends MovementsEvent {
  const MovementRemoved(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

final class MovementsCleared extends MovementsEvent {
  const MovementsCleared();
}

final class MovementsFilterChanged extends MovementsEvent {
  const MovementsFilterChanged(this.filter);
  final MovementFilter filter;
  @override
  List<Object?> get props => [filter];
}
