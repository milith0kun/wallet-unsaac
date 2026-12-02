import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => const [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user, {this.message});
  final AuthUser user;
  final String? message;
  @override
  List<Object?> get props => [user, message];
}

/// [expired] distingue una sesión perdida de un cierre voluntario.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.message, this.expired = false});
  final String? message;
  final bool expired;
  @override
  List<Object?> get props => [message, expired];
}
