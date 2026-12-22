import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/repositories/auth_repository.dart';

class UpdateProfile implements Usecase<UserEntity, ProfileInput> {
  const UpdateProfile(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(ProfileInput params) =>
      _repository.updateProfile(params);
}

/// Empty text is sent as is; the API saves it as no email or mobile.
class ProfileInput extends Equatable {
  final String fullName;
  final String designation;
  final String email;
  final String mobile;

  const ProfileInput({
    required this.fullName,
    required this.designation,
    required this.email,
    required this.mobile,
  });

  @override
  List<Object?> get props => [fullName, designation, email, mobile];
}
