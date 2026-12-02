import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({required this.uid, required this.email, this.displayName});

  final String uid;
  final String email;
  final String? displayName;

  /// Nombre a mostrar; si está vacío se usa el correo.
  String get label =>
      (displayName ?? '').trim().isEmpty ? email : displayName!.trim();

  String get initial => label.isEmpty ? '?' : label[0].toUpperCase();

  AuthUser copyWith({String? displayName}) => AuthUser(
    uid: uid,
    email: email,
    displayName: displayName ?? this.displayName,
  );

  @override
  List<Object?> get props => [uid, email, displayName];
}
