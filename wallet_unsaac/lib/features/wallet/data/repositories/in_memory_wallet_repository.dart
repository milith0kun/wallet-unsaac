import 'dart:async';

import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

class InMemoryWalletRepository implements WalletRepository {
  InMemoryWalletRepository({
    this.latency = const Duration(milliseconds: 350),
    List<Movement>? movements,
  }) : _movements = List<Movement>.of(movements ?? _demoMovements);

  final Duration latency;
  final List<Movement> _movements;

  final _changes = StreamController<void>.broadcast();

  @override
  Future<WalletSummary> loadSummary() => _run(() {}, notify: false);

  @override
  Stream<WalletSummary> watchSummary() => _watch(_snapshot);

  @override
  Stream<WalletSummary> watchTrash() => _watch(
    () => WalletSummary(
      movements: List<Movement>.unmodifiable(
        _movements.where((m) => m.isDeleted),
      ),
    ),
  );

  @override
  Future<WalletSummary> restore(String id) => _run(
    () =>
        _movements[_indexOf(id)] = _movements[_indexOf(id)].withDeletedAt(null),
  );

  @override
  Stream<WalletSummary> watchMonth(DateTime month) => _watch(() {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final list =
        _snapshot().movements
            .where((m) => !m.date.isBefore(start) && m.date.isBefore(end))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return WalletSummary(movements: list);
  });

  @override
  Future<WalletSummary> addMovement(Movement movement) =>
      _run(() => _movements.add(movement));

  @override
  Future<WalletSummary> updateMovement(Movement movement) =>
      _run(() => _movements[_indexOf(movement.id)] = movement);

  @override
  Future<WalletSummary> softDelete(String id) => _run(() {
    final index = _movements.indexWhere((m) => m.id == id);
    if (index == -1) return;
    _movements[index] = _movements[index].withDeletedAt(DateTime.now());
  });

  @override
  Future<WalletSummary> removeMovement(String id) =>
      _run(() => _movements.removeWhere((m) => m.id == id));

  @override
  Future<WalletSummary> clearMovements() => _run(() {
    final now = DateTime.now();
    for (var i = 0; i < _movements.length; i++) {
      if (!_movements[i].isDeleted) {
        _movements[i] = _movements[i].withDeletedAt(now);
      }
    }
  });

  int _indexOf(String id) {
    final index = _movements.indexWhere((m) => m.id == id);
    if (index == -1) throw Exception('Movimiento inexistente');
    return index;
  }

  WalletSummary _snapshot() => WalletSummary(
    movements: List<Movement>.unmodifiable(
      _movements.where((m) => !m.isDeleted),
    ),
  );

  Stream<WalletSummary> _watch(WalletSummary Function() read) => Stream.multi((
    controller,
  ) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (controller.isClosed) return;
    final subscription = _changes.stream.listen((_) => controller.add(read()));
    controller
      ..onCancel = subscription.cancel
      ..add(read());
  });

  Future<WalletSummary> _run(
    void Function() change, {
    bool notify = true,
  }) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    change();
    if (notify) _changes.add(null);
    return _snapshot();
  }

  static final List<Movement> _demoMovements = [
    Movement(
      id: 'tx-001',
      title: 'Sueldo de prácticas',
      category: 'Trabajo',
      amount: 1200,
      type: MovementType.income,
      date: DateTime(2026, 11, 2),
    ),
    Movement(
      id: 'tx-002',
      title: 'Beca de comedor',
      category: 'Beca',
      amount: 450,
      type: MovementType.income,
      date: DateTime(2026, 11, 3),
    ),
    Movement(
      id: 'tx-003',
      title: 'Venta de apuntes',
      category: 'Ingreso extra',
      amount: 120,
      type: MovementType.income,
      date: DateTime(2026, 11, 5),
    ),
    Movement(
      id: 'tx-004',
      title: 'Pensión universitaria',
      category: 'Educación',
      amount: 350,
      type: MovementType.expense,
      date: DateTime(2026, 11, 4),
    ),
    Movement(
      id: 'tx-005',
      title: 'Pasajes al campus',
      category: 'Transporte',
      amount: 48,
      type: MovementType.expense,
      date: DateTime(2026, 11, 6),
    ),
    Movement(
      id: 'tx-006',
      title: 'Almuerzo en el comedor',
      category: 'Alimentación',
      amount: 7.50,
      type: MovementType.expense,
      date: DateTime(2026, 11, 6),
    ),
    Movement(
      id: 'tx-007',
      title: 'Plan de internet',
      category: 'Servicios',
      amount: 89.90,
      type: MovementType.expense,
      date: DateTime(2026, 11, 7),
    ),
  ];
}
