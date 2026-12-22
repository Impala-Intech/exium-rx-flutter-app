import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/repositories/auth_repository.dart';

class GetProfileImage implements Usecase<Uint8List, NoParams> {
  const GetProfileImage(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Uint8List>> call(NoParams params) =>
      _repository.getProfileImage();
}

class UploadProfileImage implements Usecase<UserEntity, Uint8List> {
  const UploadProfileImage(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(Uint8List params) =>
      _repository.uploadProfileImage(params);
}

class RemoveProfileImage implements Usecase<UserEntity, NoParams> {
  const RemoveProfileImage(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) =>
      _repository.removeProfileImage();
}
