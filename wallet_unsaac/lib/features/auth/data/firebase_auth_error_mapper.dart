import 'package:firebase_auth/firebase_auth.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';

AuthException mapFirebaseAuthError(FirebaseAuthException error) =>
    AuthException(switch (error.code) {
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' ||
      'user-disabled' => AuthFailureReason.invalidCredentials,
      'email-already-in-use' => AuthFailureReason.emailInUse,
      'weak-password' => AuthFailureReason.weakPassword,
      'invalid-email' => AuthFailureReason.invalidEmail,
      'operation-not-allowed' => AuthFailureReason.operationNotAllowed,
      'network-request-failed' => AuthFailureReason.network,
      'too-many-requests' => AuthFailureReason.tooManyRequests,
      _ => AuthFailureReason.unknown,
    });
