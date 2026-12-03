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
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.deletedAt,
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final MovementType type;
  final DateTime date;

  /// Auditoría y borrado lógico: los escribe el repositorio.
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? createdBy;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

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
    createdAt: createdAt,
    updatedAt: updatedAt,
    createdBy: createdBy,
    deletedAt: deletedAt,
  );

  /// Marca o desmarca como eliminado sin cambiar el identificador.
  Movement withDeletedAt(DateTime? value) => Movement(
    id: id,
    title: title,
    category: category,
    amount: amount,
    type: type,
    date: date,
    createdAt: createdAt,
    updatedAt: updatedAt,
    createdBy: createdBy,
    deletedAt: value,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    category,
    amount,
    type,
    date,
    createdAt,
    updatedAt,
    createdBy,
    deletedAt,
  ];
}
