part of 'edit_profile_bloc.dart';

sealed class EditProfileEvent extends Equatable {
  const EditProfileEvent();

  @override
  List<Object?> get props => [];
}

class EditProfileSubmitted extends EditProfileEvent {
  final ProfileInput input;

  const EditProfileSubmitted(this.input);

  @override
  List<Object?> get props => [input];
}
