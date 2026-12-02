import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'support/fixtures.dart';

void main() {
  final ready = MovementsReady(WalletSummary(movements: [salary, bus]));

  test('movimientos con los mismos valores son iguales', () {
    expect(salary.copyWith(), salary);
  });

  test('la fecha distingue dos movimientos', () {
    expect(salary.copyWith(date: DateTime(2027)), isNot(salary));
  });

  test('estados con el mismo resumen son iguales', () {
    expect(MovementsReady(WalletSummary(movements: [salary, bus])), ready);
  });

  test('isSaving distingue dos estados', () {
    expect(ready.copyWith(isSaving: true), isNot(ready));
  });

  test('el mensaje distingue dos fallos', () {
    expect(const MovementsFailure('a'), isNot(const MovementsFailure('b')));
  });
}
