import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:exium_rx_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/repositories/auth_repository.dart';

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
  }) => _guard(() => _remote.login(username: username, password: password));

  @override
  Future<Either<Failure, UserEntity>> restoreSession() =>
      _guard(_remote.refreshSession);

  @override
  Future<Either<Failure, Unit>> resetPassword({
    required String currentPassword,
    required String newPassword,
  }) => _guard(() async {
    await _remote.resetPassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> logout() => _guard(() async {
    try {
      await _remote.logout();
    } on Exception {
      // The API only clears the cookies, which happens below too, so logging
      // out also works offline
    }
    await _local.clearSession();
    return unit;
  });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on InvalidCredentialException catch (e) {
      return Left(InvalidCredentialFailure(e.message));
    } on SessionExpiredException catch (e) {
      return Left(SessionExpiredFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
