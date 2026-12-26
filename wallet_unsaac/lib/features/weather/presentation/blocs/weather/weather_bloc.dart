import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

/// Gobierna la consulta del clima. No sabe nada de HTTP ni de JSON.
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc(this._repository) : super(const WeatherInitial()) {
    on<WeatherRequested>(_onRequested);
    on<WeatherRetryRequested>(_onRequested);
  }

  final WeatherRepository _repository;

  Future<void> _onRequested(
    WeatherEvent event,
    Emitter<WeatherState> emit,
  ) async {
    if (state is WeatherLoading) return;
    emit(const WeatherLoading());
    try {
      emit(WeatherReady(await _repository.fetchCurrentWeather()));
    } on WeatherException catch (error) {
      emit(WeatherFailure(error.message, error.reason));
    } on Exception {
      emit(
        const WeatherFailure(
          WeatherMessages.unknown,
          WeatherFailureReason.unknown,
        ),
      );
    }
  }
}
