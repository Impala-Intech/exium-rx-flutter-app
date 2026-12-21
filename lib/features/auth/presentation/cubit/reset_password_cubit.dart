import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/reset_password.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'reset_password_state.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit(this._resetPassword) : super(const ResetPasswordInitial());

  final ResetPassword _resetPassword;

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state is ResetPasswordInProgress) return;
    emit(const ResetPasswordInProgress());

    final result = await _resetPassword(
      ResetPasswordParams(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
    // The page may have been closed in the meantime
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => ResetPasswordFailed(failure.message),
        (_) => const ResetPasswordSucceeded(),
      ),
    );
  }
}
