import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/update/domain/entity/app_release.dart';

abstract class UpdateRepository {
  /// The version of the app that is running, such as `1.0.0-alpha.1`.
  String get currentVersion;

  /// The newest release, when it is newer than [currentVersion]. Null when
  /// the app is up to date.
  Future<Either<Failure, AppRelease?>> checkForUpdate();

  /// Downloads the APK of [release], and answers with the file's path.
  /// [onProgress] gets a fraction from 0 to 1, or null when the size isn't
  /// known. Fails with a [DownloadCancelledFailure] after [cancelDownload].
  Future<Either<Failure, String>> downloadUpdate(
    AppRelease release, {
    required void Function(double? progress) onProgress,
  });

  void cancelDownload();

  /// Opens the system's installer on the APK at [path].
  Future<Either<Failure, Unit>> install(String path);
}
