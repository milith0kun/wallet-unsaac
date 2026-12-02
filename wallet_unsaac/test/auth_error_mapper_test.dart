import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/auth/data/firebase_auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';

void main() {
  const cases = {
    'user-not-found': AuthFailureReason.invalidCredentials,
    'wrong-password': AuthFailureReason.invalidCredentials,
    'invalid-credential': AuthFailureReason.invalidCredentials,
    'email-already-in-use': AuthFailureReason.emailInUse,
    'weak-password': AuthFailureReason.weakPassword,
    'invalid-email': AuthFailureReason.invalidEmail,
    'operation-not-allowed': AuthFailureReason.operationNotAllowed,
    'network-request-failed': AuthFailureReason.network,
    'too-many-requests': AuthFailureReason.tooManyRequests,
    'codigo-desconocido': AuthFailureReason.unknown,
  };

  for (final MapEntry(:key, :value) in cases.entries) {
    test('$key se traduce a ${value.name}', () {
      final result = mapFirebaseAuthError(FirebaseAuthException(code: key));
      expect(result.reason, value);
    });
  }
}
