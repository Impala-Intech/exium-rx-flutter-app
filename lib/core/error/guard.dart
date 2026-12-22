import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/error/failures.dart';

/// Runs [action] and turns the app's exceptions into failures.
Future<Either<Failure, T>> guard<T>(Future<T> Function() action) async {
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
  } on DownloadCancelledException {
    return const Left(DownloadCancelledFailure());
  }
}
