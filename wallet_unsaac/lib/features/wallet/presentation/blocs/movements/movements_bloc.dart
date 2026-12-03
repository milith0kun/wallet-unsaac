import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc(this._repository) : super(const MovementsInitial()) {
    // restartable cancela la suscripción anterior al reintentar o cambiar
    // de usuario.
    on<MovementsSessionEvent>(_onSession, transformer: restartable());
    on<MovementAdded>(
      (event, emit) => _change(
        emit,
        () => _repository.addMovement(event.movement),
        'No se pudo registrar el movimiento.',
        optimistic: (list) => [...list, event.movement],
      ),
    );
    on<MovementUpdated>(
      (event, emit) => _change(
        emit,
        () => _repository.updateMovement(event.movement),
        'No se pudo editar el movimiento.',
        optimistic: (list) => [
          for (final m in list) m.id == event.movement.id ? event.movement : m,
        ],
      ),
    );
    on<MovementRemoved>((event, emit) async {
      final movements = state.data?.summary.movements;
      if (movements != null && !movements.any((m) => m.id == event.id)) return;
      await _change(
        emit,
        () => _repository.softDelete(event.id),
        'No se pudo eliminar el movimiento.',
        optimistic: (list) => list.where((m) => m.id != event.id).toList(),
      );
    });
    on<MovementRestored>(
      (event, emit) => _change(
        emit,
        () => _repository.restore(event.id),
        'No se pudo restaurar el movimiento.',
      ),
    );
    on<MovementPurged>(
      (event, emit) => _change(
        emit,
        () => _repository.removeMovement(event.id),
        'No se pudo eliminar definitivamente.',
      ),
    );
    on<MovementsCleared>(
      (event, emit) => _change(
        emit,
        _repository.clearMovements,
        'No se pudo vaciar el historial.',
        optimistic: (_) => const [],
      ),
    );
    on<MovementsQueryChanged>((event, emit) {
      final current = state.data;
      if (current != null) emit(current.copyWith(query: event.query));
    });
    on<MovementsFilterChanged>((event, emit) {
      final current = state.data;
      if (current != null) emit(current.copyWith(filter: event.filter));
    });
  }

  static const loadError = 'No se pudo cargar el resumen de la billetera.';

  final WalletRepository _repository;

  Future<void> _onSession(
    MovementsSessionEvent event,
    Emitter<MovementsState> emit,
  ) async {
    if (event is MovementsStopped) {
      emit(const MovementsInitial());
      return;
    }
    if (state.data == null) emit(const MovementsLoading());
    await emit.forEach<WalletSummary>(
      _repository.watchSummary(),
      onData: (summary) {
        final current = state.data;
        return current == null
            ? MovementsReady(summary)
            : current.copyWith(summary: summary);
      },
      onError: (_, _) => MovementsFailure(loadError, previous: state.data),
    );
  }

  /// Escrituras en curso.
  int _pending = 0;

  /// Actualización optimista: se muestra el resultado esperado y, si el
  /// repositorio falla, se revierte al resumen anterior.
  Future<void> _change(
    Emitter<MovementsState> emit,
    Future<WalletSummary> Function() operation,
    String errorMessage, {
    List<Movement> Function(List<Movement>)? optimistic,
  }) async {
    final before = state.data;
    // Salir del fallo anterior permite notificar dos fallos iguales seguidos.
    if (state is MovementsFailure && before != null) emit(before);
    _pending++;
    if (before != null) {
      emit(
        before.copyWith(
          isSaving: true,
          summary: optimistic == null
              ? null
              : WalletSummary(movements: optimistic(before.summary.movements)),
        ),
      );
    }
    try {
      final summary = await operation();
      _pending--;
      final saving = _pending > 0;
      emit(
        state.data?.copyWith(summary: summary, isSaving: saving) ??
            MovementsReady(summary),
      );
    } on Exception {
      _pending--;
      emit(
        MovementsFailure(
          errorMessage,
          previous: state.data?.copyWith(
            summary: before?.summary,
            isSaving: _pending > 0,
          ),
        ),
      );
    }
  }
}
