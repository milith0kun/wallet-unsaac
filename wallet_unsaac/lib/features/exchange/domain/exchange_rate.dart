import 'package:equatable/equatable.dart';

/// Cuántos soles vale un dólar.
class ExchangeRate extends Equatable {
  const ExchangeRate({required this.penPerUsd, required this.updatedAt});

  final double penPerUsd;
  final DateTime updatedAt;

  double toUsd(double soles) => soles / penPerUsd;

  @override
  List<Object?> get props => [penPerUsd, updatedAt];
}

abstract interface class ExchangeRepository {
  /// Lanza ApiException si no se puede obtener el tipo de cambio.
  Future<ExchangeRate> fetchUsdRate();
}
