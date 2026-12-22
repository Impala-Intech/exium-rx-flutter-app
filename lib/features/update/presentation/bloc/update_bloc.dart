import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/update/domain/entity/app_release.dart';
import 'package:exium_rx_app/features/update/domain/usecases/check_for_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/download_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/install_update.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'update_event.dart';
part 'update_state.dart';

/// Updates the app from the APK of its newest release on GitHub. For the
/// whole app, so a download goes on when its dialog closes.
class UpdateBloc extends Bloc<UpdateEvent, UpdateState> {
  UpdateBloc({
    required this._checkForUpdate,
    required this._downloadUpdate,
    required this._installUpdate,
    required this.currentVersion,
    required this.canInstall,
  }) : super(const UpdateIdle()) {
    on<UpdateCheckRequested>((event, emit) => _check(emit, quiet: false));
    on<UpdateLaunchCheckRequested>(_onLaunchCheckRequested);
    on<UpdateDownloadRequested>(_onDownloadRequested);
    on<UpdateDownloadCancelled>((event, emit) => _downloadUpdate.cancel());
    on<UpdateInstallRequested>(
      (event, emit) => _install(emit, path: _downloadedPath),
    );
  }

  final CheckForUpdate _checkForUpdate;
  final DownloadUpdate _downloadUpdate;
  final InstallUpdate _installUpdate;

  /// The version that is running, to show.
  final String currentVersion;

  /// Whether the app can install an APK itself. Only on Android: elsewhere
  /// the release opens on GitHub.
  final bool canInstall;

  bool _checkedOnLaunch = false;

  String? get _downloadedPath => switch (state) {
    UpdateDownloaded(:final path) => path,
    _ => null,
  };

  /// Once a run of the app, only where the app can install the update, and
  /// quiet when it fails: the user didn't ask.
  Future<void> _onLaunchCheckRequested(
    UpdateLaunchCheckRequested event,
    Emitter<UpdateState> emit,
  ) async {
    if (_checkedOnLaunch || !canInstall) return;
    _checkedOnLaunch = true;
    await _check(emit, quiet: true);
  }

  Future<void> _check(Emitter<UpdateState> emit, {required bool quiet}) async {
    // An update is already found or on its way, or being looked for
    if (state
        case UpdateChecking() || UpdateDownloading() || UpdateDownloaded()) {
      return;
    }

    emit(UpdateChecking(quiet: quiet));
    final result = await _checkForUpdate(NoParams());
    emit(
      result.fold(
        (failure) => quiet ? const UpdateIdle() : UpdateFailed(failure.message),
        (release) =>
            release == null ? const UpdateUpToDate() : UpdateAvailable(release),
      ),
    );
  }

  /// Downloads the offered release, then opens the installer on it.
  Future<void> _onDownloadRequested(
    UpdateDownloadRequested event,
    Emitter<UpdateState> emit,
  ) async {
    final release = state.release;
    if (release == null || state is UpdateDownloading) return;

    emit(UpdateDownloading(release));
    // The percent last shown. -1 before any, null when the size is unknown
    int? shown = -1;
    final result = await _downloadUpdate(
      DownloadUpdateParams(
        release,
        onProgress: (progress) {
          // A new state for each whole percent, not each chunk
          final percent = progress == null ? null : (progress * 100).floor();
          if (emit.isDone || percent == shown) return;
          shown = percent;
          emit(UpdateDownloading(release, progress: progress?.clamp(0, 1)));
        },
      ),
    );
    await result.fold(
      (failure) async => emit(
        failure is DownloadCancelledFailure
            ? UpdateAvailable(release)
            : UpdateFailed(failure.message, release: release),
      ),
      (path) => _install(emit, path: path),
    );
  }

  /// Opens the installer on the downloaded APK: again, when the user left
  /// it before installing.
  Future<void> _install(Emitter<UpdateState> emit, {String? path}) async {
    final release = state.release;
    if (release == null || path == null) return;

    final result = await _installUpdate(path);
    emit(
      UpdateDownloaded(
        release,
        path: path,
        error: result.fold((failure) => failure.message, (_) => null),
      ),
    );
  }
}
