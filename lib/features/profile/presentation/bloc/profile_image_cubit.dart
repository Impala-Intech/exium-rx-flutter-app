import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/profile_image.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileImageState {
  /// Null while loading, when the user has no photo, or it couldn't be loaded.
  final Uint8List? bytes;

  /// The [UserEntity.imagePath] that [bytes] belong to.
  final String? path;

  /// A new photo is being uploaded, or the photo removed.
  final bool isSaving;

  const ProfileImageState({this.bytes, this.path, this.isSaving = false});
}

/// The logged in user's photo, for the whole app. Follows the [AuthBloc]:
/// loads the photo when its [UserEntity.imagePath] changes.
class ProfileImageCubit extends Cubit<ProfileImageState> {
  ProfileImageCubit({
    required this._getImage,
    required this._uploadImage,
    required this._removeImage,
    required AuthBloc authBloc,
  }) : super(const ProfileImageState()) {
    _onAuthChanged(authBloc.state);
    _authSubscription = authBloc.stream.listen(_onAuthChanged);
  }

  final GetProfileImage _getImage;
  final UploadProfileImage _uploadImage;
  final RemoveProfileImage _removeImage;
  late final StreamSubscription<AuthState> _authSubscription;

  void _onAuthChanged(AuthState auth) {
    final path = switch (auth) {
      Authenticated(:final user) => user.imagePath,
      _ => null,
    };
    if (path == state.path) return;

    emit(ProfileImageState(path: path, isSaving: state.isSaving));
    if (path != null) unawaited(_load(path));
  }

  Future<void> _load(String path) async {
    final result = await _getImage(NoParams());
    // The photo changed again while this one loaded
    if (isClosed || state.path != path) return;
    // Without it the initials show
    final bytes = result.fold((_) => null, (bytes) => bytes);
    emit(ProfileImageState(bytes: bytes, path: path, isSaving: state.isSaving));
  }

  /// Answers with the saved user, to give to [AuthUserChanged].
  Future<Either<Failure, UserEntity>> upload(Uint8List bytes) =>
      _save(() => _uploadImage(bytes), bytes: bytes);

  Future<Either<Failure, UserEntity>> remove() =>
      _save(() => _removeImage(NoParams()));

  Future<Either<Failure, UserEntity>> _save(
    Future<Either<Failure, UserEntity>> Function() action, {
    Uint8List? bytes,
  }) async {
    emit(
      ProfileImageState(bytes: state.bytes, path: state.path, isSaving: true),
    );
    final result = await action();
    if (isClosed) return result;
    emit(
      result.fold(
        (_) => ProfileImageState(bytes: state.bytes, path: state.path),
        // The photo is already here, so it isn't loaded again
        (user) => ProfileImageState(bytes: bytes, path: user.imagePath),
      ),
    );
    return result;
  }

  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    return super.close();
  }
}
