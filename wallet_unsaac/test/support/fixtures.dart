import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

final salary = Movement(
  id: 'a',
  title: 'Sueldo',
  category: 'Trabajo',
  amount: 100,
  type: MovementType.income,
  date: DateTime(2026, 11, 2),
);

final bus = Movement(
  id: 'b',
  title: 'Pasaje',
  category: 'Transporte',
  amount: 20,
  type: MovementType.expense,
  date: DateTime(2026, 11, 3),
);

InMemoryWalletRepository repository() =>
    InMemoryWalletRepository(latency: Duration.zero, movements: [salary, bus]);

/// Las altas y bajas fallan; la lectura falla salvo que [canLoad] sea true.
class FailingRepository extends InMemoryWalletRepository {
  FailingRepository({this.canLoad = false})
    : super(latency: Duration.zero, movements: [salary, bus]);

  final bool canLoad;

  @override
  Future<WalletSummary> loadSummary() =>
      canLoad ? super.loadSummary() : Future.error(Exception('lectura'));

  @override
  Stream<WalletSummary> watchSummary() =>
      canLoad ? super.watchSummary() : Stream.error(Exception('lectura'));

  @override
  Future<WalletSummary> addMovement(Movement movement) =>
      Future.error(Exception('alta'));

  @override
  Future<WalletSummary> removeMovement(String id) =>
      Future.error(Exception('baja'));

  @override
  Future<WalletSummary> softDelete(String id) =>
      Future.error(Exception('baja'));

  @override
  Future<WalletSummary> updateMovement(Movement movement) =>
      Future.error(Exception('edicion'));
}
