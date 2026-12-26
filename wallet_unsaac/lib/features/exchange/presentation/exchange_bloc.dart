import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/network/api_exception.dart';
import 'package:wallet_unsaac/features/exchange/domain/exchange_rate.dart';

sealed class ExchangeState extends Equatable {
  const ExchangeState();
  @override
  List<Object?> get props => const [];
}

final class ExchangeInitial extends ExchangeState {
  const ExchangeInitial();
}

final class ExchangeLoading extends ExchangeState {
  const ExchangeLoading();
}

final class ExchangeReady extends ExchangeState {
  const ExchangeReady(this.rate);
  final ExchangeRate rate;
  @override
  List<Object?> get props => [rate];
}

final class ExchangeFailure extends ExchangeState {
  const ExchangeFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

/// Un solo evento: pedir el tipo de cambio (también sirve para reintentar).
final class ExchangeRequested {
  const ExchangeRequested();
}

class ExchangeBloc extends Bloc<ExchangeRequested, ExchangeState> {
  ExchangeBloc(ExchangeRepository repository) : super(const ExchangeInitial()) {
    on<ExchangeRequested>((event, emit) async {
      if (state is ExchangeLoading) return;
      emit(const ExchangeLoading());
      try {
        emit(ExchangeReady(await repository.fetchUsdRate()));
      } on ApiException catch (error) {
        emit(ExchangeFailure(error.message));
      } on Exception {
        emit(const ExchangeFailure(ApiMessages.unknown));
      }
    });
  }
}
