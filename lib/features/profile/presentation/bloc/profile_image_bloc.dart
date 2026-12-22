import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/profile_image.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'profile_image_event.dart';
part 'profile_image_state.dart';

/// The logged in user's photo, for the whole app. Follows the [AuthBloc]:
/// loads the photo when its [UserEntity.imagePath] changes.
class ProfileImageBloc extends Bloc<ProfileImageEvent, ProfileImageState> {
  ProfileImageBloc({
    required this._getImage,
    required this._uploadImage,
    required this._removeImage,
    required AuthBloc authBloc,
  }) : super(const ProfileImageState()) {
    on<_ProfileImagePathChanged>(_onPathChanged);
    on<ProfileImageUploadRequested>(
      (event, emit) =>
          _save(emit, () => _uploadImage(event.bytes), bytes: event.bytes),
    );
    on<ProfileImageRemoveRequested>(
      (event, emit) =>
          _save(emit, () => _removeImage(NoParams()), removed: true),
    );

    add(_ProfileImagePathChanged(_pathOf(authBloc.state)));
    _authSubscription = authBloc.stream.listen(
      (auth) => add(_ProfileImagePathChanged(_pathOf(auth))),
    );
  }

  final GetProfileImage _getImage;
  final UploadProfileImage _uploadImage;
  final RemoveProfileImage _removeImage;
  late final StreamSubscription<AuthState> _authSubscription;

  static String? _pathOf(AuthState auth) => switch (auth) {
    Authenticated(:final user) => user.imagePath,
    _ => null,
  };

  Future<void> _onPathChanged(
    _ProfileImagePathChanged event,
    Emitter<ProfileImageState> emit,
  ) async {
    final path = event.path;
    if (path == state.path) return;

    emit(ProfileImageState(path: path, isSaving: state.isSaving));
    if (path == null) return;

    final result = await _getImage(NoParams());
    // The photo changed again while this one loaded
    if (state.path != path) return;
    // Without it the initials show
    final bytes = result.fold((_) => null, (bytes) => bytes);
    emit(ProfileImageState(bytes: bytes, path: path, isSaving: state.isSaving));
  }

  Future<void> _save(
    Emitter<ProfileImageState> emit,
    Future<Either<Failure, UserEntity>> Function() action, {
    Uint8List? bytes,
    bool removed = false,
  }) async {
    if (state.isSaving) return;
    emit(
      ProfileImageState(bytes: state.bytes, path: state.path, isSaving: true),
    );
    final result = await action();
    emit(
      result.fold(
        (failure) => ProfileImageState(
          bytes: state.bytes,
          path: state.path,
          outcome: ProfileImageSaveFailed(failure.message),
        ),
        // The photo is already here, so it isn't loaded again
        (user) => ProfileImageState(
          bytes: bytes,
          path: user.imagePath,
          outcome: ProfileImageSaved(user, removed: removed),
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    return super.close();
  }
}
