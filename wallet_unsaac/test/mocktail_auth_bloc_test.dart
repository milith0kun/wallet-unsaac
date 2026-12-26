import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  const user = AuthUser(uid: 'u1', email: 'a@unsaac.edu.pe');
  late MockAuthRepository repository;
  setUp(() => repository = MockAuthRepository());

  blocTest<AuthBloc, AuthState>(
    'login correcto',
    setUp: () => when(
      () => repository.signIn(any(), any()),
    ).thenAnswer((_) async => user),
    build: () => AuthBloc(repository),
    act: (bloc) =>
        bloc.add(const AuthLoginRequested('a@unsaac.edu.pe', 'secreta1')),
    expect: () => const [AuthLoading(), AuthAuthenticated(user)],
    verify: (_) => verify(
      () => repository.signIn('a@unsaac.edu.pe', 'secreta1'),
    ).called(1),
  );

  blocTest<AuthBloc, AuthState>(
    'credenciales incorrectas',
    setUp: () => when(
      () => repository.signIn(any(), any()),
    ).thenThrow(const AuthException(AuthFailureReason.invalidCredentials)),
    build: () => AuthBloc(repository),
    act: (bloc) => bloc.add(const AuthLoginRequested('a@b.pe', 'mala123')),
    expect: () => const [
      AuthLoading(),
      AuthUnauthenticated(message: 'Correo o contraseña incorrectos.'),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'el stream restaura la sesión',
    setUp: () => when(
      () => repository.authStateChanges(),
    ).thenAnswer((_) => Stream.value(user)),
    build: () => AuthBloc(repository),
    act: (bloc) => bloc.add(const AuthStarted()),
    expect: () => const [AuthLoading(), AuthAuthenticated(user)],
    verify: (_) => verify(() => repository.authStateChanges()).called(1),
  );

  blocTest<AuthBloc, AuthState>(
    'cierre de sesión',
    setUp: () => when(() => repository.signOut()).thenAnswer((_) async {}),
    build: () => AuthBloc(repository),
    seed: () => const AuthAuthenticated(user),
    act: (bloc) => bloc.add(const AuthLogoutRequested()),
    expect: () => const [
      AuthUnauthenticated(message: AuthBloc.loggedOutMessage),
    ],
    verify: (_) => verify(() => repository.signOut()).called(1),
  );
}
