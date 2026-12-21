part of 'reset_password_cubit.dart';

sealed class ResetPasswordState extends Equatable {
  const ResetPasswordState();

  @override
  List<Object?> get props => [];
}

class ResetPasswordInitial extends ResetPasswordState {
  const ResetPasswordInitial();
}

class ResetPasswordInProgress extends ResetPasswordState {
  const ResetPasswordInProgress();
}

class ResetPasswordSucceeded extends ResetPasswordState {
  const ResetPasswordSucceeded();
}

class ResetPasswordFailed extends ResetPasswordState {
  final String message;

  const ResetPasswordFailed(this.message);

  @override
  List<Object?> get props => [message];
}
