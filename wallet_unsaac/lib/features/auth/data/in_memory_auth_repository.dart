import 'dart:async';

import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';

/// Modo local de demostración: no es autenticación real ni guarda en disco.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({AuthUser? signedIn}) : _user = signedIn;

  static const demoEmail = 'estudiante@unsaac.edu.pe';
  static const demoPassword = 'wallet123';

  final _changes = StreamController<AuthUser?>.broadcast();
  final _passwords = <String, String>{demoEmail: demoPassword};
  AuthUser? _user;

  String _normalize(String email) => email.trim().toLowerCase();

  AuthUser _enter(String email) {
    final user = AuthUser(uid: 'local-$email', email: email);
    _user = user;
    _changes.add(user);
    return user;
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<AuthUser> signIn(String email, String password) async {
    final key = _normalize(email);
    if (_passwords[key] != password) {
      throw const AuthException(AuthFailureReason.invalidCredentials);
    }
    return _enter(key);
  }

  @override
  Future<AuthUser> register(String email, String password) async {
    final key = _normalize(email);
    if (_passwords.containsKey(key)) {
      throw const AuthException(AuthFailureReason.emailInUse);
    }
    _passwords[key] = password;
    return _enter(key);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _changes.add(null);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<AuthUser> updateDisplayName(String name) async {
    final user = _user;
    if (user == null) throw const AuthException(AuthFailureReason.unknown);
    return _user = user.copyWith(displayName: name);
  }
}
