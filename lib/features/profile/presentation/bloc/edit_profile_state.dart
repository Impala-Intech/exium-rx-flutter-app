part of 'edit_profile_bloc.dart';

sealed class EditProfileState extends Equatable {
  const EditProfileState();

  @override
  List<Object?> get props => [];
}

class EditProfileInitial extends EditProfileState {
  const EditProfileInitial();
}

class EditProfileInProgress extends EditProfileState {
  const EditProfileInProgress();
}

class EditProfileSucceeded extends EditProfileState {
  final UserEntity user;

  const EditProfileSucceeded(this.user);

  @override
  List<Object?> get props => [user];
}

class EditProfileFailed extends EditProfileState {
  final String message;

  const EditProfileFailed(this.message);

  @override
  List<Object?> get props => [message];
}
