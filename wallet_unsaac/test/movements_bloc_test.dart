import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'support/fixtures.dart';

void main() {
  final ready = MovementsReady(WalletSummary(movements: [salary, bus]));
  final added = Movement(
    id: 'c',
    title: 'Extra',
    category: 'Ingreso extra',
    amount: 10,
    type: MovementType.income,
    date: DateTime(2026, 11, 4),
  );

  test('estado inicial', () {
    expect(MovementsBloc(repository()).state, const MovementsInitial());
  });

  blocTest<MovementsBloc, MovementsState>(
    'carga',
    build: () => MovementsBloc(repository()),
    act: (b) => b.add(const MovementsStarted()),
    expect: () => [const MovementsLoading(), ready],
  );

  blocTest<MovementsBloc, MovementsState>(
    'alta optimista y confirmación',
    build: () => MovementsBloc(repository()),
    seed: () => ready,
    act: (b) => b.add(MovementAdded(added)),
    expect: () => [
      MovementsReady(
        WalletSummary(movements: [salary, bus, added]),
        isSaving: true,
      ),
      MovementsReady(WalletSummary(movements: [salary, bus, added])),
    ],
  );

  blocTest<MovementsBloc, MovementsState>(
    'baja',
    build: () => MovementsBloc(repository()),
    seed: () => ready,
    act: (b) => b.add(const MovementRemoved('b')),
    expect: () => [
      MovementsReady(WalletSummary(movements: [salary]), isSaving: true),
      MovementsReady(WalletSummary(movements: [salary])),
    ],
  );

  blocTest<MovementsBloc, MovementsState>(
    'suprimir un id inexistente no emite',
    build: () => MovementsBloc(repository()),
    seed: () => ready,
    act: (b) => b.add(const MovementRemoved('zz')),
    expect: () => <MovementsState>[],
  );

  blocTest<MovementsBloc, MovementsState>(
    'limpieza',
    build: () => MovementsBloc(repository()),
    seed: () => ready,
    act: (b) => b.add(const MovementsCleared()),
    expect: () => [
      const MovementsReady(WalletSummary(movements: []), isSaving: true),
      const MovementsReady(WalletSummary(movements: [])),
    ],
  );

  blocTest<MovementsBloc, MovementsState>(
    'reto 1: la edición conserva la posición y cambia el saldo',
    build: () => MovementsBloc(repository()),
    seed: () => ready,
    act: (b) => b.add(MovementUpdated(salary.copyWith(amount: 200))),
    verify: (b) {
      final summary = b.state.data!.summary;
      expect(summary.movements.map((m) => m.id), ['a', 'b']);
      expect(summary.balance, 180);
    },
  );

  blocTest<MovementsBloc, MovementsState>(
    'fallo de carga sin datos previos',
    build: () => MovementsBloc(FailingRepository()),
    act: (b) => b.add(const MovementsStarted()),
    expect: () => [
      const MovementsLoading(),
      const MovementsFailure(MovementsBloc.loadError),
    ],
  );

  blocTest<MovementsBloc, MovementsState>(
    'fallo de alta conserva la lista',
    build: () => MovementsBloc(FailingRepository()),
    seed: () => ready,
    act: (b) => b.add(MovementAdded(added)),
    expect: () => [
      MovementsReady(
        WalletSummary(movements: [salary, bus, added]),
        isSaving: true,
      ),
      MovementsFailure('No se pudo registrar el movimiento.', previous: ready),
    ],
  );

  blocTest<MovementsBloc, MovementsState>(
    'fallo de baja conserva la lista',
    build: () => MovementsBloc(FailingRepository()),
    seed: () => ready,
    act: (b) => b.add(const MovementRemoved('a')),
    expect: () => [
      MovementsReady(WalletSummary(movements: [bus]), isSaving: true),
      MovementsFailure('No se pudo eliminar el movimiento.', previous: ready),
    ],
  );

  for (final (filter, ids) in [
    (MovementFilter.income, ['a']),
    (MovementFilter.expense, ['b']),
    (MovementFilter.all, ['a', 'b']),
  ]) {
    blocTest<MovementsBloc, MovementsState>(
      'reto 4: filtro ${filter.name} sin cambiar el saldo',
      build: () => MovementsBloc(repository()),
      seed: () => ready,
      act: (b) => b.add(MovementsFilterChanged(filter)),
      verify: (b) {
        expect(b.state.data!.visibleMovements.map((m) => m.id), ids);
        expect(b.state.data!.summary.balance, 80);
      },
    );
  }

  blocTest<MovementsBloc, MovementsState>(
    'reto 4: el filtro se conserva al agregar',
    build: () => MovementsBloc(repository()),
    seed: () => ready.copyWith(filter: MovementFilter.expense),
    act: (b) => b.add(MovementAdded(added)),
    verify: (b) => expect(b.state.data!.filter, MovementFilter.expense),
  );

  blocTest<MovementsBloc, MovementsState>(
    'S6 reto 1: una edición fallida revierte el dato',
    build: () => MovementsBloc(FailingRepository()),
    seed: () => ready,
    act: (b) => b.add(MovementUpdated(salary.copyWith(amount: 999))),
    verify: (b) {
      expect(b.state, isA<MovementsFailure>());
      expect(b.state.data!.summary.balance, 80);
    },
  );

  blocTest<MovementsBloc, MovementsState>(
    'S6 reto 2: busca por título o categoría y combina el tipo',
    build: () => MovementsBloc(repository()),
    seed: () => ready,
    act: (b) => b.add(const MovementsQueryChanged('transp')),
    verify: (b) {
      expect(b.state.data!.visibleMovements.map((m) => m.id), ['b']);
      expect(
        b.state.data!.copyWith(filter: MovementFilter.income).visibleMovements,
        isEmpty,
      );
    },
  );

  blocTest<MovementsBloc, MovementsState>(
    'S6 reto 3: eliminar y restaurar conserva el id',
    build: () => MovementsBloc(repository()),
    seed: () => ready,
    act: (b) async {
      b.add(const MovementRemoved('a'));
      await Future<void>.delayed(Duration.zero);
      b.add(const MovementRestored('a'));
    },
    wait: const Duration(milliseconds: 10),
    verify: (b) =>
        expect(b.state.data!.summary.movements.map((m) => m.id), ['a', 'b']),
  );
}
