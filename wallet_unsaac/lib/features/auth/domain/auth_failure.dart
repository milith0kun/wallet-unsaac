enum AuthFailureReason {
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  operationNotAllowed,
  network,
  tooManyRequests,
  unknown,
}

abstract final class AuthMessages {
  static String of(AuthFailureReason reason) => switch (reason) {
    AuthFailureReason.invalidCredentials => 'Correo o contraseña incorrectos.',
    AuthFailureReason.emailInUse => 'Ese correo ya está registrado.',
    AuthFailureReason.weakPassword => 'La contraseña es demasiado débil.',
    AuthFailureReason.invalidEmail => 'El correo no es válido.',
    AuthFailureReason.operationNotAllowed =>
      'El acceso con correo no está habilitado.',
    AuthFailureReason.network => 'Sin conexión. Revisa tu red.',
    AuthFailureReason.tooManyRequests => 'Demasiados intentos. Espera.',
    AuthFailureReason.unknown => 'Ocurrió un error inesperado.',
  };
}

class AuthException implements Exception {
  const AuthException(this.reason);
  final AuthFailureReason reason;
  String get message => AuthMessages.of(reason);
}
