part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// The saved session is being checked.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// The saved session couldn't be checked, for example without a connection.
class AuthRestoreFailed extends AuthState {
  final String message;

  const AuthRestoreFailed(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthLoginInProgress extends AuthState {
  const AuthLoginInProgress();
}

class Authenticated extends AuthState {
  final UserEntity user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {
  /// Why, when it's something to tell the user.
  final String? message;

  const Unauthenticated([this.message]);

  @override
  List<Object?> get props => [message];
}
