part of 'update_bloc.dart';

sealed class UpdateEvent extends Equatable {
  const UpdateEvent();

  @override
  List<Object?> get props => [];
}

/// The user asked whether there is a newer release.
class UpdateCheckRequested extends UpdateEvent {
  const UpdateCheckRequested();
}

/// Checks once a run of the app, quietly: see [UpdateChecking.quiet].
class UpdateLaunchCheckRequested extends UpdateEvent {
  const UpdateLaunchCheckRequested();
}

/// Downloads the offered release, then opens the installer on it.
class UpdateDownloadRequested extends UpdateEvent {
  const UpdateDownloadRequested();
}

class UpdateDownloadCancelled extends UpdateEvent {
  const UpdateDownloadCancelled();
}

/// Opens the installer on the downloaded APK again.
class UpdateInstallRequested extends UpdateEvent {
  const UpdateInstallRequested();
}
