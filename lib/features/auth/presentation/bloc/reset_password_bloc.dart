import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/reset_password.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'reset_password_event.dart';
part 'reset_password_state.dart';

class ResetPasswordBloc extends Bloc<ResetPasswordEvent, ResetPasswordState> {
  ResetPasswordBloc(this._resetPassword) : super(const ResetPasswordInitial()) {
    on<ResetPasswordSubmitted>(_onSubmitted);
  }

  final ResetPassword _resetPassword;

  Future<void> _onSubmitted(
    ResetPasswordSubmitted event,
    Emitter<ResetPasswordState> emit,
  ) async {
    if (state is ResetPasswordInProgress) return;
    emit(const ResetPasswordInProgress());

    final result = await _resetPassword(
      ResetPasswordParams(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      ),
    );
    emit(
      result.fold(
        (failure) => ResetPasswordFailed(failure.message),
        (_) => const ResetPasswordSucceeded(),
      ),
    );
  }
}
