import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/auth/data/firebase_auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_validators.dart';

void main() {
  test('valida el correo', () {
    expect(AuthValidators.email('a@unsaac.edu.pe'), isNull);
    expect(AuthValidators.email('a@'), isNotNull);
  });

  test('valida contraseña y confirmación', () {
    expect(AuthValidators.password('12345'), isNotNull);
    expect(AuthValidators.confirmation('123456', '123456'), isNull);
  });

  test('traduce los códigos de Firebase', () {
    for (final (code, reason) in [
      ('wrong-password', AuthFailureReason.invalidCredentials),
      ('user-not-found', AuthFailureReason.invalidCredentials),
      ('email-already-in-use', AuthFailureReason.emailInUse),
      ('operation-not-allowed', AuthFailureReason.operationNotAllowed),
      ('otro-codigo', AuthFailureReason.unknown),
    ]) {
      expect(
        mapFirebaseAuthError(FirebaseAuthException(code: code)).reason,
        reason,
      );
    }
  });
}
