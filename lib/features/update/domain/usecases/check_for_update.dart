import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/update/domain/entity/app_release.dart';
import 'package:exium_rx_app/features/update/domain/repositories/update_repository.dart';

/// Answers with the newer release, or null when the app is up to date.
class CheckForUpdate implements Usecase<AppRelease?, NoParams> {
  const CheckForUpdate(this._repository);

  final UpdateRepository _repository;

  @override
  Future<Either<Failure, AppRelease?>> call(NoParams params) =>
      _repository.checkForUpdate();
}
