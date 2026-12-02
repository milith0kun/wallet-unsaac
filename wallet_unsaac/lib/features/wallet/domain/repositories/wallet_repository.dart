import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Cada operación devuelve el resumen actualizado.
abstract interface class WalletRepository {
  Future<WalletSummary> loadSummary();
  Future<WalletSummary> addMovement(Movement movement);
  Future<WalletSummary> updateMovement(Movement movement);

  /// Idempotente: un identificador inexistente no es un error.
  Future<WalletSummary> removeMovement(String id);
  Future<WalletSummary> clearMovements();
}
