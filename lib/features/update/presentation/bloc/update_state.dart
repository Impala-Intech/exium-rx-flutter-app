part of 'update_bloc.dart';

sealed class UpdateState extends Equatable {
  const UpdateState();

  /// The release being offered, once one is found.
  AppRelease? get release => null;

  @override
  List<Object?> get props => [release];
}

/// Not checked yet.
class UpdateIdle extends UpdateState {
  const UpdateIdle();
}

class UpdateChecking extends UpdateState {
  const UpdateChecking({this.quiet = false});

  /// The app checked on launch, not the user: a failure isn't shown, and
  /// ends in [UpdateIdle].
  final bool quiet;

  @override
  List<Object?> get props => [quiet];
}

class UpdateUpToDate extends UpdateState {
  const UpdateUpToDate();
}

class UpdateAvailable extends UpdateState {
  const UpdateAvailable(this.release);

  @override
  final AppRelease release;
}

class UpdateDownloading extends UpdateState {
  const UpdateDownloading(this.release, {this.progress});

  @override
  final AppRelease release;

  /// From 0 to 1. Null when the size isn't known.
  final double? progress;

  @override
  List<Object?> get props => [release, progress];
}

/// The APK is downloaded, and the installer was opened on it.
class UpdateDownloaded extends UpdateState {
  const UpdateDownloaded(this.release, {required this.path, this.error});

  @override
  final AppRelease release;
  final String path;

  /// Why the installer didn't open, if it didn't.
  final String? error;

  @override
  List<Object?> get props => [release, path, error];
}

class UpdateFailed extends UpdateState {
  const UpdateFailed(this.message, {this.release});

  final String message;

  /// Null when the check failed, so there is nothing to download.
  @override
  final AppRelease? release;

  @override
  List<Object?> get props => [message, release];
}
