import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';

import 'support/fake_auth.dart';

void main() {
  late FakeAuthRepository repo;
  setUp(() => repo = FakeAuthRepository());

  const wrong = 'Correo o contraseña incorrectos.';

  test('estado inicial', () {
    expect(AuthBloc(repo).state, const AuthInitial());
  });

  blocTest<AuthBloc, AuthState>(
    'restaura la sesión guardada',
    build: () => AuthBloc(FakeAuthRepository(initial: user)),
    act: (b) => b.add(const AuthStarted()),
    expect: () => const [AuthLoading(), AuthAuthenticated(user)],
  );

  blocTest<AuthBloc, AuthState>(
    'acceso correcto',
    build: () => AuthBloc(repo),
    act: (b) => b.add(const AuthLoginRequested('a@b.pe', '123456')),
    expect: () => const [AuthLoading(), AuthAuthenticated(user)],
  );

  blocTest<AuthBloc, AuthState>(
    'acceso con error',
    build: () => AuthBloc(
      FakeAuthRepository(failure: AuthFailureReason.invalidCredentials),
    ),
    act: (b) => b.add(const AuthLoginRequested('a@b.pe', '123456')),
    expect: () => const [AuthLoading(), AuthUnauthenticated(message: wrong)],
  );

  blocTest<AuthBloc, AuthState>(
    'registro',
    build: () => AuthBloc(repo),
    act: (b) => b.add(const AuthRegisterRequested('a@b.pe', '123456')),
    expect: () => const [AuthLoading(), AuthAuthenticated(user)],
  );

  blocTest<AuthBloc, AuthState>(
    'cierre de sesión',
    build: () => AuthBloc(repo),
    seed: () => const AuthAuthenticated(user),
    act: (b) => b.add(const AuthLogoutRequested()),
    expect: () => const [
      AuthUnauthenticated(message: AuthBloc.loggedOutMessage),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'cierre fallido conserva el usuario',
    build: () =>
        AuthBloc(FakeAuthRepository(failure: AuthFailureReason.network)),
    seed: () => const AuthAuthenticated(user),
    act: (b) => b.add(const AuthLogoutRequested()),
    expect: () => const [
      AuthAuthenticated(user, message: 'Sin conexión. Revisa tu red.'),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'reto 1: mensaje genérico al recuperar',
    build: () => AuthBloc(repo),
    act: (b) => b.add(const AuthPasswordResetRequested('a@b.pe')),
    expect: () => const [
      AuthLoading(),
      AuthUnauthenticated(message: AuthBloc.resetMessage),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'reto 1: error al recuperar',
    build: () =>
        AuthBloc(FakeAuthRepository(failure: AuthFailureReason.network)),
    act: (b) => b.add(const AuthPasswordResetRequested('a@b.pe')),
    expect: () => const [
      AuthLoading(),
      AuthUnauthenticated(message: 'Sin conexión. Revisa tu red.'),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'reto 2: cambia el nombre sin perder el uid',
    build: () => AuthBloc(repo),
    seed: () => const AuthAuthenticated(user),
    act: (b) => b.add(const AuthDisplayNameChanged(' Edmil ')),
    verify: (b) {
      final state = b.state as AuthAuthenticated;
      expect(state.user.uid, 'u1');
      expect(state.user.displayName, 'Edmil');
    },
  );

  blocTest<AuthBloc, AuthState>(
    'reto 2: nombre vacío no se guarda',
    build: () => AuthBloc(repo),
    seed: () => const AuthAuthenticated(user),
    act: (b) => b.add(const AuthDisplayNameChanged('  ')),
    expect: () => const [
      AuthAuthenticated(user, message: AuthBloc.emptyNameMessage),
    ],
  );

  test('reto 3: distingue expiración de cierre voluntario', () async {
    for (final voluntary in [false, true]) {
      final fake = FakeAuthRepository(initial: user);
      final bloc = AuthBloc(fake)..add(const AuthStarted());
      await bloc.stream.firstWhere((s) => s is AuthAuthenticated);
      await Future<void>.delayed(Duration.zero);
      if (voluntary) {
        bloc.add(const AuthLogoutRequested());
      } else {
        fake.changes.add(null);
      }
      final state = await bloc.stream.firstWhere(
        (s) => s is AuthUnauthenticated,
      );
      expect((state as AuthUnauthenticated).expired, !voluntary);
      await bloc.close();
    }
  });
}
