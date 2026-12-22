part of 'profile_image_bloc.dart';

sealed class ProfileImageEvent extends Equatable {
  const ProfileImageEvent();

  @override
  List<Object?> get props => [];
}

/// Uploads a new photo. Its [ProfileImageState.outcome] has the saved user,
/// to give to [AuthUserChanged].
class ProfileImageUploadRequested extends ProfileImageEvent {
  final Uint8List bytes;

  const ProfileImageUploadRequested(this.bytes);

  @override
  List<Object?> get props => [bytes];
}

/// Removes the photo. Its [ProfileImageState.outcome] has the saved user,
/// to give to [AuthUserChanged].
class ProfileImageRemoveRequested extends ProfileImageEvent {
  const ProfileImageRemoveRequested();
}

/// The [AuthBloc]'s user has another photo, or none.
class _ProfileImagePathChanged extends ProfileImageEvent {
  final String? path;

  const _ProfileImagePathChanged(this.path);

  @override
  List<Object?> get props => [path];
}
