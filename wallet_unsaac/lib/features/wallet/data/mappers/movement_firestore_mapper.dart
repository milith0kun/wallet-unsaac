import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Conversión entre la entidad y el documento. El id es el del documento.
abstract final class MovementFirestoreMapper {
  static Map<String, dynamic> toMap(Movement movement) => {
    'title': movement.title,
    'category': movement.category,
    'amount': movement.amount,
    'type': movement.type.name,
    'date': Timestamp.fromDate(movement.date),
  };

  static Movement fromMap(String id, Map<String, dynamic> map) => Movement(
    id: id,
    title: map['title'] as String? ?? 'Sin título',
    category: map['category'] as String? ?? '',
    amount: (map['amount'] as num?)?.toDouble() ?? 0,
    type: map['type'] == MovementType.income.name
        ? MovementType.income
        : MovementType.expense,
    date: _date(map['date']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    createdAt: _date(map['createdAt']),
    updatedAt: _date(map['updatedAt']),
    createdBy: map['createdBy'] as String?,
    deletedAt: _date(map['deletedAt']),
  );

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
