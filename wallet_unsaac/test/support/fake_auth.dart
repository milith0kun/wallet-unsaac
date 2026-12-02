import 'dart:async';

import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';

const user = AuthUser(uid: 'u1', email: 'a@unsaac.edu.pe');

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.initial, this.failure});

  final AuthUser? initial;

  /// Si no es nulo, toda operación falla con este motivo.
  AuthFailureReason? failure;
  final changes = StreamController<AuthUser?>.broadcast();

  void _check() {
    if (failure != null) throw AuthException(failure!);
  }

  @override
  AuthUser? get currentUser => initial;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield initial;
    yield* changes.stream;
  }

  @override
  Future<AuthUser> signIn(String email, String password) async {
    _check();
    return user;
  }

  @override
  Future<AuthUser> register(String email, String password) async {
    _check();
    return user;
  }

  @override
  Future<void> signOut() async => _check();

  @override
  Future<void> sendPasswordResetEmail(String email) async => _check();

  @override
  Future<AuthUser> updateDisplayName(String name) async {
    _check();
    return user.copyWith(displayName: name);
  }
}
