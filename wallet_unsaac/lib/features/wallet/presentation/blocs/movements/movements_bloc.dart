import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc(this._repository) : super(const MovementsInitial()) {
    on<MovementsStarted>(_onStarted);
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
        () => _repository.removeMovement(event.id),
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

  Future<void> _onStarted(
    MovementsStarted event,
    Emitter<MovementsState> emit,
  ) async {
    final previous = state.data;
    // Al recargar con datos visibles no se reemplaza la lista por un spinner.
    if (previous == null) emit(const MovementsLoading());
    try {
      final summary = await _repository.loadSummary();
      emit(
        MovementsReady(
          summary,
          filter: state.data?.filter ?? MovementFilter.all,
        ),
      );
    } on Exception {
      emit(MovementsFailure(loadError, previous: previous));
    }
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
