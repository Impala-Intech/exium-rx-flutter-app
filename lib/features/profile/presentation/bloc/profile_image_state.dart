part of 'profile_image_bloc.dart';

class ProfileImageState {
  /// Null while loading, when the user has no photo, or it couldn't be loaded.
  final Uint8List? bytes;

  /// The [UserEntity.imagePath] that [bytes] belong to.
  final String? path;

  /// A new photo is being uploaded, or the photo removed.
  final bool isSaving;

  /// How the save that just ended went. Only on the state that ends it.
  final ProfileImageSaveOutcome? outcome;

  const ProfileImageState({
    this.bytes,
    this.path,
    this.isSaving = false,
    this.outcome,
  });
}

sealed class ProfileImageSaveOutcome {
  const ProfileImageSaveOutcome();
}

class ProfileImageSaved extends ProfileImageSaveOutcome {
  const ProfileImageSaved(this.user, {required this.removed});

  final UserEntity user;

  /// The photo was removed, not uploaded.
  final bool removed;
}

class ProfileImageSaveFailed extends ProfileImageSaveOutcome {
  const ProfileImageSaveFailed(this.message);

  final String message;
}
