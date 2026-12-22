import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/update/domain/repositories/update_repository.dart';

/// Opens the system's installer on a downloaded APK, given its path.
class InstallUpdate implements Usecase<Unit, String> {
  const InstallUpdate(this._repository);

  final UpdateRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String path) => _repository.install(path);
}
