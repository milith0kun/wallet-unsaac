import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Las escrituras devuelven el resumen actualizado de movimientos activos.
abstract interface class WalletRepository {
  Future<WalletSummary> loadSummary();

  /// Emite el estado actual y cada cambio posterior.
  Stream<WalletSummary> watchSummary();

  /// Movimientos activos del mes indicado, del más reciente al más antiguo.
  Stream<WalletSummary> watchMonth(DateTime month);

  /// Movimientos en la papelera.
  Stream<WalletSummary> watchTrash();

  /// Saca un movimiento de la papelera conservando su id.
  Future<WalletSummary> restore(String id);

  Future<WalletSummary> addMovement(Movement movement);
  Future<WalletSummary> updateMovement(Movement movement);

  /// Borrado lógico: el documento se conserva con deletedAt.
  Future<WalletSummary> softDelete(String id);

  /// Borrado definitivo. Idempotente.
  Future<WalletSummary> removeMovement(String id);
  Future<WalletSummary> clearMovements();
}
