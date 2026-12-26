import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

Movement _move(
  String id,
  String category,
  double amount,
  DateTime date, [
  MovementType type = MovementType.expense,
]) => Movement(
  id: id,
  title: 'Movimiento $id',
  category: category,
  amount: amount,
  type: type,
  date: date,
);

/// Dos meses con importes que obligan a sumar en céntimos.
final sample = WalletSummary(
  movements: [
    _move('1', 'Trabajo', 1000, DateTime(2026, 11, 1), MovementType.income),
    _move('2', 'Comida', 100.10, DateTime(2026, 11, 5, 23, 59)),
    _move('3', 'Transporte', 50.10, DateTime(2026, 11, 5, 8)),
    _move('4', 'Comida', 100.10, DateTime(2026, 10, 20)),
  ],
);
