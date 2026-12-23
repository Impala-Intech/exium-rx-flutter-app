import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:exium_rx_app/features/update/data/datasources/release_remote_data_source.dart';
import 'package:exium_rx_app/features/update/data/repositories/update_repository_impl.dart';
import 'package:exium_rx_app/features/update/domain/entity/app_release.dart';
import 'package:exium_rx_app/features/update/domain/usecases/check_for_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/download_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/install_update.dart';
import 'package:exium_rx_app/features/update/presentation/bloc/update_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers the releases list with JSON, and any other URL with fake APK bytes.
class FakeGitHub implements HttpClientAdapter {
  FakeGitHub(this.releases, {this.status = 200});

  final List<Map<String, dynamic>> releases;
  final int status;
  final apk = Uint8List.fromList(List.filled(1000, 7));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path.endsWith('/releases')) {
      return ResponseBody.fromString(
        jsonEncode(
          status == 200
              ? {'success': true, 'data': releases}
              : {'success': false, 'message': 'Unexpected error occurred.'},
        ),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromBytes(
      apk,
      200,
      headers: {
        Headers.contentLengthHeader: ['${apk.length}'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> release(
  String tag, {
  bool prerelease = false,
  bool draft = false,
  bool apk = true,
}) => {
  'tag_name': tag,
  'name': 'Release $tag',
  'body': 'Notes for $tag',
  'draft': draft,
  'prerelease': prerelease,
  'html_url': 'https://github.com/x/y/releases/tag/$tag',
  'published_at': '2026-12-01T10:00:00Z',
  'assets': [
    if (apk)
      {
        'name': 'app-release.apk',
        'size': 1000,
        'browser_download_url': 'https://github.com/x/y/releases/$tag.apk',
      },
    {
      'name': 'notes.txt',
      'size': 3,
      'browser_download_url': 'https://github.com/x/y/notes.txt',
    },
  ],
};

/// Asks [bloc] to check, and answers with the release it found.
Future<AppRelease?> check(UpdateBloc bloc) async {
  final ended = bloc.stream.firstWhere((state) => state is! UpdateChecking);
  bloc.add(const UpdateCheckRequested());
  return (await ended).release;
}

void main() {
  late Directory tempDir;
  late List<String> installed;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('update_test');
    installed = [];
  });

  tearDown(() => tempDir.delete(recursive: true));

  UpdateBloc blocWith(
    List<Map<String, dynamic>> releases, {
    String current = '1.0.0',
    int status = 200,
  }) {
    final repository = UpdateRepositoryImpl(
      remote: ReleaseRemoteDataSourceImpl(
        Dio()..httpClientAdapter = FakeGitHub(releases, status: status),
        releasesUrl: 'https://api.test/api/v1/app/releases',
      ),
      currentVersion: current,
      downloadDirectory: () async => tempDir,
      installer: (path) async {
        installed.add(path);
        return null;
      },
    );
    return UpdateBloc(
      checkForUpdate: CheckForUpdate(repository),
      downloadUpdate: DownloadUpdate(repository),
      installUpdate: InstallUpdate(repository),
      currentVersion: current,
      canInstall: true,
    );
  }

  test('reads tags with and without a v', () {
    expect(
      ReleaseRemoteDataSourceImpl.parseVersion('v1.2.3')?.toString(),
      '1.2.3',
    );
    expect(
      ReleaseRemoteDataSourceImpl.parseVersion('1.0.0-alpha.2')?.toString(),
      '1.0.0-alpha.2',
    );
    expect(ReleaseRemoteDataSourceImpl.parseVersion('latest'), isNull);
  });

  test('offers the newest release with an APK', () async {
    final bloc = blocWith([
      release('v1.1.0'),
      release('v1.3.0', apk: false),
      release('v1.4.0', draft: true),
      release('v1.2.0'),
      release('nightly'),
    ]);

    final found = await check(bloc);

    expect(found?.version.toString(), '1.2.0');
    expect(found?.apkUrl, 'https://github.com/x/y/releases/v1.2.0.apk');
    expect(found?.notes, 'Notes for v1.2.0');
    expect(bloc.state, isA<UpdateAvailable>());
  });

  test('is up to date when nothing is newer', () async {
    final bloc = blocWith([release('v1.0.0'), release('v0.9.0')]);

    expect(await check(bloc), isNull);
    expect(bloc.state, isA<UpdateUpToDate>());
  });

  test('offers pre-releases only to a pre-release', () async {
    final releases = [
      release('v1.1.0-beta.1', prerelease: true),
      release('v1.0.1'),
    ];

    final stable = await check(blocWith(releases));
    expect(stable?.version.toString(), '1.0.1');

    final alpha = await check(blocWith(releases, current: '1.0.0-alpha.1'));
    expect(alpha?.version.toString(), '1.1.0-beta.1');
  });

  test('a later alpha is newer than an earlier one', () async {
    final bloc = blocWith([
      release('v1.0.0-alpha.2', prerelease: true),
    ], current: '1.0.0-alpha.1');

    expect((await check(bloc))?.version.toString(), '1.0.0-alpha.2');
  });

  test('says why the check failed', () async {
    final bloc = blocWith([], status: 500);

    expect(await check(bloc), isNull);
    expect(bloc.state, const UpdateFailed('Unexpected error occurred.'));
  });

  test('is quiet when the check on launch fails, and checks once', () async {
    final bloc = blocWith([], status: 500);

    final states = <UpdateState>[];
    bloc.stream.listen(states.add);
    bloc.add(const UpdateLaunchCheckRequested());
    await bloc.stream.firstWhere((state) => state is! UpdateChecking);
    expect(states, [const UpdateChecking(quiet: true), const UpdateIdle()]);

    final again = blocWith([release('v2.0.0')]);
    again.add(const UpdateLaunchCheckRequested());
    final found = await again.stream.firstWhere(
      (state) => state is! UpdateChecking,
    );
    expect(found, isA<UpdateAvailable>());

    // Not again
    final later = <UpdateState>[];
    again.stream.listen(later.add);
    again.add(const UpdateLaunchCheckRequested());
    await pumpEventQueue();
    expect(later, isEmpty);
  });

  test('downloads the APK and opens the installer on it', () async {
    final bloc = blocWith([release('v1.2.0')]);
    await check(bloc);

    final states = <UpdateState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const UpdateDownloadRequested());
    await bloc.stream.firstWhere((state) => state is UpdateDownloaded);
    await subscription.cancel();

    expect(states.first, isA<UpdateDownloading>());
    final done = bloc.state as UpdateDownloaded;
    expect(done.error, isNull);
    expect(done.path, endsWith('exium-rx-1.2.0.apk'));
    expect(await File(done.path).length(), 1000);
    expect(installed, [done.path]);
    // Only the whole file is left
    expect(tempDir.listSync().map((e) => e.path), [done.path]);
  });
}
