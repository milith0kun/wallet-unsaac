import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
        showSaving: true,
      ),
    );
    on<MovementUpdated>(
      (event, emit) => _change(
        emit,
        () => _repository.updateMovement(event.movement),
        'No se pudo editar el movimiento.',
      ),
    );
    on<MovementRemoved>(
      (event, emit) => _change(
        emit,
        () => _repository.softDelete(event.id),
        'No se pudo eliminar el movimiento.',
      ),
    );
    on<MovementsCleared>(
      (event, emit) => _change(
        emit,
        _repository.clearMovements,
        'No se pudo vaciar el historial.',
      ),
    );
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

  Future<void> _change(
    Emitter<MovementsState> emit,
    Future<WalletSummary> Function() operation,
    String errorMessage, {
    bool showSaving = false,
  }) async {
    final before = state.data;
    // Salir del fallo anterior permite notificar dos fallos iguales seguidos.
    if (state is MovementsFailure && before != null) emit(before);
    if (showSaving && before != null) emit(before.copyWith(isSaving: true));
    try {
      final summary = await operation();
      emit(
        MovementsReady(
          summary,
          filter: state.data?.filter ?? MovementFilter.all,
        ),
      );
    } on Exception {
      emit(
        MovementsFailure(
          errorMessage,
          previous: state.data?.copyWith(isSaving: false),
        ),
      );
    }
  }
}
