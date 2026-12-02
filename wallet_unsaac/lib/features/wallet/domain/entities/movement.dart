import 'package:equatable/equatable.dart';

enum MovementType { income, expense }

class Movement extends Equatable {
  const Movement({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final MovementType type;
  final DateTime date;

  bool get isIncome => type == MovementType.income;
  double get signedAmount => isIncome ? amount : -amount;

  /// El identificador no se puede cambiar.
  Movement copyWith({
    String? title,
    String? category,
    double? amount,
    MovementType? type,
    DateTime? date,
  }) => Movement(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    type: type ?? this.type,
    date: date ?? this.date,
  );

  @override
  List<Object?> get props => [id, title, category, amount, type, date];
}
