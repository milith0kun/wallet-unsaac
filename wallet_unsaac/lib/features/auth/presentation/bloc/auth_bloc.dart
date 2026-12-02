import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(
      (e, emit) => _enter(emit, () => _repository.signIn(e.email, e.password)),
    );
    on<AuthRegisterRequested>(
      (e, emit) =>
          _enter(emit, () => _repository.register(e.email, e.password)),
    );
    on<AuthLogoutRequested>(_onLogout);
    on<AuthPasswordResetRequested>(_onReset);
    on<AuthDisplayNameChanged>(_onName);
  }

  static const loggedOutMessage = 'Cerraste sesión.';
  static const expiredMessage = 'Tu sesión expiró.';
  static const emptyNameMessage = 'El nombre no puede ir vacío.';
  static const resetMessage =
      'Si el correo está registrado, recibirás un enlace para restablecerla.';

  final AuthRepository _repository;
  bool _signingOut = false;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await emit.forEach<AuthUser?>(
      _repository.authStateChanges(),
      onData: (user) {
        if (user != null) return AuthAuthenticated(user);
        final current = state;
        if (current is AuthUnauthenticated) return current;
        if (_signingOut) {
          return const AuthUnauthenticated(message: loggedOutMessage);
        }
        if (current is AuthAuthenticated) {
          return const AuthUnauthenticated(
            message: expiredMessage,
            expired: true,
          );
        }
        return const AuthUnauthenticated();
      },
    );
  }

  Future<void> _enter(
    Emitter<AuthState> emit,
    Future<AuthUser> Function() action,
  ) async {
    _signingOut = false;
    emit(const AuthLoading());
    try {
      emit(AuthAuthenticated(await action()));
    } on AuthException catch (error) {
      emit(AuthUnauthenticated(message: error.message));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    _signingOut = true;
    try {
      await _repository.signOut();
      emit(const AuthUnauthenticated(message: loggedOutMessage));
    } on AuthException catch (error) {
      _signingOut = false;
      emit(AuthAuthenticated(current.user, message: error.message));
    }
  }

  Future<void> _onReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _repository.sendPasswordResetEmail(event.email);
      emit(const AuthUnauthenticated(message: resetMessage));
    } on AuthException catch (error) {
      // No se revela si el correo existe.
      final hidden = error.reason == AuthFailureReason.invalidCredentials;
      emit(AuthUnauthenticated(message: hidden ? resetMessage : error.message));
    }
  }

  Future<void> _onName(
    AuthDisplayNameChanged event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    final name = event.name.trim();
    if (name.isEmpty) {
      emit(AuthAuthenticated(current.user, message: emptyNameMessage));
      return;
    }
    try {
      emit(AuthAuthenticated(await _repository.updateDisplayName(name)));
    } on AuthException catch (error) {
      emit(AuthAuthenticated(current.user, message: error.message));
    }
  }
}
