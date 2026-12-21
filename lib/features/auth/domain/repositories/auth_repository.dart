import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';

abstract class AuthRepository {
  /// Emits when the user has to log in again.
  Stream<void> get onSessionExpired;

  Future<Either<Failure, UserEntity>> login({
    required String username,
    required String password,
  });

  /// Continues the saved session. Fails with a [SessionExpiredFailure] when
  /// there is none or it has expired.
  Future<Either<Failure, UserEntity>> restoreSession();

  Future<Either<Failure, Unit>> resetPassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Either<Failure, Unit>> logout();
}
