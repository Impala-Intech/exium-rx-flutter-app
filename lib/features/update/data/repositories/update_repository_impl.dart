import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/error/guard.dart';
import 'package:exium_rx_app/features/update/data/datasources/release_remote_data_source.dart';
import 'package:exium_rx_app/features/update/domain/entity/app_release.dart';
import 'package:exium_rx_app/features/update/domain/repositories/update_repository.dart';
import 'package:open_filex/open_filex.dart';

/// Opens the installer on an APK. Answers with an error message, or null.
typedef ApkInstaller = Future<String?> Function(String path);

Future<String?> openApkInstaller(String path) async {
  final result = await OpenFilex.open(
    path,
    type: 'application/vnd.android.package-archive',
  );
  return switch (result.type) {
    ResultType.done => null,
    ResultType.fileNotFound => 'The update was not found. Download it again',
    ResultType.permissionDenied =>
      'Allow this app to install apps, then try again',
    ResultType.noAppToOpen || ResultType.error => "Couldn't open the installer",
  };
}

class UpdateRepositoryImpl implements UpdateRepository {
  UpdateRepositoryImpl({
    required this._remote,
    required this.currentVersion,
    required this._downloadDirectory,
    this._installer = openApkInstaller,
  });

  final ReleaseRemoteDataSource _remote;
  final Future<Directory> Function() _downloadDirectory;
  final ApkInstaller _installer;

  @override
  final String currentVersion;

  @override
  Future<Either<Failure, AppRelease?>> checkForUpdate() => guard(() async {
    final current = ReleaseRemoteDataSourceImpl.parseVersion(currentVersion);
    if (current == null) {
      throw ServerException("Can't read this app's version: $currentVersion");
    }
    // A tester on a pre-release gets the next one. Anyone else gets only
    // finished releases.
    final newest = await _remote.getNewestRelease(
      includePreReleases: current.isPreRelease,
    );
    return newest != null && newest.version > current ? newest : null;
  });

  @override
  Future<Either<Failure, String>> downloadUpdate(
    AppRelease release, {
    required void Function(double? progress) onProgress,
  }) => guard(
    () async => _remote.downloadApk(
      release,
      directory: await _downloadDirectory(),
      onProgress: onProgress,
    ),
  );

  @override
  void cancelDownload() => _remote.cancelDownload();

  @override
  Future<Either<Failure, Unit>> install(String path) => guard(() async {
    final error = await _installer(path);
    if (error != null) throw ServerException(error);
    return unit;
  });
}
