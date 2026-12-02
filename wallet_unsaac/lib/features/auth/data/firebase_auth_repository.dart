import 'package:firebase_auth/firebase_auth.dart';
import 'package:wallet_unsaac/features/auth/data/firebase_auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  AuthUser? _map(User? user) => user == null
      ? null
      : AuthUser(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
        );

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (error) {
      throw mapFirebaseAuthError(error);
    }
  }

  AuthUser _require(User? user) {
    final mapped = _map(user);
    if (mapped == null) throw const AuthException(AuthFailureReason.unknown);
    return mapped;
  }

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AuthUser?> authStateChanges() => _auth.authStateChanges().map(_map);

  @override
  Future<AuthUser> signIn(String email, String password) => _guard(() async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _require(result.user);
  });

  @override
  Future<AuthUser> register(String email, String password) => _guard(() async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _require(result.user);
  });

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<AuthUser> updateDisplayName(String name) => _guard(() async {
    await _auth.currentUser?.updateDisplayName(name);
    await _auth.currentUser?.reload();
    return _require(_auth.currentUser);
  });
}
