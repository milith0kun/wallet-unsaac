import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

import 'support/fixtures.dart';

void main() {
  test('toMap escribe los cinco campos y convierte la fecha', () {
    final map = MovementFirestoreMapper.toMap(salary);
    expect(map.keys, ['title', 'category', 'amount', 'type', 'date']);
    expect(map['date'], Timestamp.fromDate(salary.date));
  });

  test('fromMap toma el id del documento', () {
    final result = MovementFirestoreMapper.fromMap(
      'a',
      MovementFirestoreMapper.toMap(salary),
    );
    expect(result, salary);
  });

  test('los campos faltantes usan valores seguros', () {
    final result = MovementFirestoreMapper.fromMap('x', {});
    expect(result.title, 'Sin título');
    expect(result.amount, 0);
    expect(result.type, MovementType.expense);
  });

  test('reto 3: conserva auditoría y borrado lógico', () {
    final when = DateTime(2026, 11, 23, 10);
    final result = MovementFirestoreMapper.fromMap('x', {
      'createdAt': Timestamp.fromDate(when),
      'updatedAt': Timestamp.fromDate(when),
      'createdBy': 'u1',
      'deletedAt': Timestamp.fromDate(when),
    });
    expect(result.createdAt, when);
    expect(result.updatedAt, when);
    expect(result.createdBy, 'u1');
    expect(result.isDeleted, isTrue);
  });
}
