import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/error/guard.dart';
import 'package:exium_rx_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:exium_rx_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/update_profile.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this._remote,
    required this._local,
    required this.onSessionExpired,
  });

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  final Stream<void> onSessionExpired;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String username,
    required String password,
  }) => guard(() => _remote.login(username: username, password: password));

  @override
  Future<Either<Failure, UserEntity>> restoreSession() =>
      guard(_remote.refreshSession);

  @override
  Future<Either<Failure, Unit>> resetPassword({
    required String currentPassword,
    required String newPassword,
  }) => guard(() async {
    await _remote.resetPassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return unit;
  });

  @override
  Future<Either<Failure, UserEntity>> updateProfile(ProfileInput input) =>
      guard(() => _remote.updateProfile(input));

  @override
  Future<Either<Failure, Uint8List>> getProfileImage() =>
      guard(_remote.getProfileImage);

  @override
  Future<Either<Failure, UserEntity>> uploadProfileImage(Uint8List bytes) =>
      guard(() => _remote.uploadProfileImage(bytes));

  @override
  Future<Either<Failure, UserEntity>> removeProfileImage() =>
      guard(_remote.removeProfileImage);

  @override
  Future<Either<Failure, Unit>> logout() => guard(() async {
    try {
      await _remote.logout();
    } on Exception {
      // The API only clears the cookies, which happens below too, so logging
      // out also works offline
    }
    await _local.clearSession();
    return unit;
  });
}
