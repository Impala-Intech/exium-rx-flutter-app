import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/update_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'edit_profile_event.dart';
part 'edit_profile_state.dart';

class EditProfileBloc extends Bloc<EditProfileEvent, EditProfileState> {
  EditProfileBloc(this._updateProfile) : super(const EditProfileInitial()) {
    on<EditProfileSubmitted>(_onSubmitted);
  }

  final UpdateProfile _updateProfile;

  Future<void> _onSubmitted(
    EditProfileSubmitted event,
    Emitter<EditProfileState> emit,
  ) async {
    if (state is EditProfileInProgress) return;
    emit(const EditProfileInProgress());

    final result = await _updateProfile(event.input);
    emit(
      result.fold(
        (failure) => EditProfileFailed(failure.message),
        EditProfileSucceeded.new,
      ),
    );
  }
}
