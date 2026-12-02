abstract final class AuthValidators {
  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Escribe tu correo';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)
        ? null
        : 'Correo no válido';
  }

  static String? password(String? value) =>
      (value ?? '').length < 6 ? 'Mínimo 6 caracteres' : null;

  static String? confirmation(String? value, String password) =>
      value == password ? null : 'Las contraseñas no coinciden';
}
