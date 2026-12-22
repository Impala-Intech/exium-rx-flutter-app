import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/network/dio_error_mapper.dart';
import 'package:exium_rx_app/features/update/domain/entity/app_release.dart';
import 'package:pub_semver/pub_semver.dart';

abstract class ReleaseRemoteDataSource {
  /// The newest published release that has an APK, or null when there is
  /// none. Pre-releases count only when [includePreReleases].
  Future<AppRelease?> getNewestRelease({required bool includePreReleases});

  /// Downloads the APK of [release] into [directory], and answers with the
  /// file's path. [onProgress] gets a fraction from 0 to 1, or null when the
  /// size isn't known.
  Future<String> downloadApk(
    AppRelease release, {
    required Directory directory,
    required void Function(double? progress) onProgress,
  });

  /// Stops the download that is under way, if any.
  void cancelDownload();
}

class ReleaseRemoteDataSourceImpl implements ReleaseRemoteDataSource {
  ReleaseRemoteDataSourceImpl(this._dio);

  /// Not the API's Dio: GitHub needs neither its base URL nor its cookies.
  final Dio _dio;

  CancelToken? _cancelToken;

  @override
  Future<AppRelease?> getNewestRelease({
    required bool includePreReleases,
  }) async {
    final List<dynamic> body;
    try {
      final response = await _dio.get<List<dynamic>>(
        ApiUrls.githubReleases,
        queryParameters: {'per_page': 30},
        options: Options(
          headers: {
            'Accept': 'application/vnd.github+json',
            'X-GitHub-Api-Version': '2022-11-28',
          },
        ),
      );
      body = response.data ?? const [];
    } on DioException catch (e) {
      throw mapDioException(e);
    }

    AppRelease? newest;
    for (final json in body.whereType<Map<String, dynamic>>()) {
      final release = parseRelease(json, includePreReleases);
      if (release != null &&
          (newest == null || release.version > newest.version)) {
        newest = release;
      }
    }
    return newest;
  }

  /// Null for a draft, an unwanted pre-release, a tag that isn't a version,
  /// or a release without an APK.
  static AppRelease? parseRelease(
    Map<String, dynamic> json,
    bool includePreReleases,
  ) {
    if (json['draft'] == true) return null;
    if (json['prerelease'] == true && !includePreReleases) return null;

    final tag = json['tag_name'];
    if (tag is! String) return null;
    final version = parseVersion(tag);
    if (version == null) return null;
    if (version.isPreRelease && !includePreReleases) return null;

    final assets = json['assets'];
    if (assets is! List) return null;
    final apk = assets.whereType<Map<String, dynamic>>().where((asset) {
      final name = asset['name'];
      return name is String &&
          name.toLowerCase().endsWith('.apk') &&
          asset['browser_download_url'] is String;
    }).firstOrNull;
    if (apk == null) return null;

    final name = json['name'];
    final notes = json['body'];
    final size = apk['size'];
    final published = json['published_at'];
    return AppRelease(
      version: version,
      name: name is String && name.trim().isNotEmpty ? name.trim() : tag,
      notes: notes is String && notes.trim().isNotEmpty ? notes.trim() : null,
      apkUrl: apk['browser_download_url'] as String,
      apkSize: size is int ? size : null,
      pageUrl: json['html_url'] is String ? json['html_url'] as String : '',
      publishedAt: published is String ? DateTime.tryParse(published) : null,
    );
  }

  /// Reads a tag such as `v1.2.0` or `1.2.0-beta.1`. Null when it isn't one.
  static Version? parseVersion(String tag) {
    final text = tag.trim().replaceFirst(RegExp('^[vV]'), '');
    try {
      return Version.parse(text);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<String> downloadApk(
    AppRelease release, {
    required Directory directory,
    required void Function(double? progress) onProgress,
  }) async {
    await directory.create(recursive: true);
    // Older downloads would only take up space
    await for (final entity in directory.list()) {
      if (entity is File && entity.path.endsWith('.apk')) {
        await entity.delete().catchError((_) => entity);
      }
    }

    final path = '${directory.path}/exium-rx-${release.version}.apk';
    final partPath = '$path.part';
    final cancelToken = _cancelToken = CancelToken();
    try {
      await _dio.download(
        release.apkUrl,
        partPath,
        cancelToken: cancelToken,
        options: Options(receiveTimeout: const Duration(minutes: 2)),
        onReceiveProgress: (received, total) {
          final size = total > 0 ? total : release.apkSize;
          onProgress(size != null && size > 0 ? received / size : null);
        },
      );
      // Renamed only when whole, so a broken file is never installed
      await File(partPath).rename(path);
      return path;
    } on DioException catch (e) {
      await File(partPath).delete().catchError((_) => File(partPath));
      if (CancelToken.isCancel(e)) throw const DownloadCancelledException();
      throw mapDioException(e);
    } on FileSystemException {
      throw const CacheException("Couldn't save the update");
    } finally {
      if (identical(_cancelToken, cancelToken)) _cancelToken = null;
    }
  }

  @override
  void cancelDownload() => _cancelToken?.cancel();
}
