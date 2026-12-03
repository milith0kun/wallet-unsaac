import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({required this.uid, required this.email, this.displayName});

  final String uid;
  final String email;
  final String? displayName;

  /// Nombre a mostrar; si está vacío se usa el correo.
  String get label =>
      (displayName ?? '').trim().isEmpty ? email : displayName!.trim();

  /// Nombre corto para saludar: primer nombre o la parte local del correo.
  String get shortName {
    final name = (displayName ?? '').trim();
    return name.isEmpty
        ? email.split('@').first
        : name.split(RegExp(r'\s+')).first;
  }

  String get initial => label.isEmpty ? '?' : label[0].toUpperCase();

  AuthUser copyWith({String? displayName}) => AuthUser(
    uid: uid,
    email: email,
    displayName: displayName ?? this.displayName,
  );

  @override
  List<Object?> get props => [uid, email, displayName];
}
