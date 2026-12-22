part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// The app was opened, or the user retries after [AuthRestoreFailed].
class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;

  const AuthLoginRequested({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];

  // Keeps the password out of logs
  @override
  bool get stringify => false;
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// The user's details changed, for example after a profile update.
class AuthUserChanged extends AuthEvent {
  final UserEntity user;

  const AuthUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

class _AuthSessionExpired extends AuthEvent {
  const _AuthSessionExpired();
}
