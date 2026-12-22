import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/update/domain/entity/app_release.dart';
import 'package:exium_rx_app/features/update/domain/repositories/update_repository.dart';

class DownloadUpdateParams {
  final AppRelease release;

  /// A fraction from 0 to 1, or null when the size isn't known.
  final void Function(double? progress) onProgress;

  const DownloadUpdateParams(this.release, {required this.onProgress});
}

/// Answers with the path of the downloaded APK.
class DownloadUpdate implements Usecase<String, DownloadUpdateParams> {
  const DownloadUpdate(this._repository);

  final UpdateRepository _repository;

  @override
  Future<Either<Failure, String>> call(DownloadUpdateParams params) =>
      _repository.downloadUpdate(params.release, onProgress: params.onProgress);

  void cancel() => _repository.cancelDownload();
}
