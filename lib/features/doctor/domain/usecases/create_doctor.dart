import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

class CreateDoctor implements Usecase<Unit, CreateDoctorParams> {
  const CreateDoctor(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(CreateDoctorParams params) =>
      _repository.createDoctor(params);
}

enum Gender {
  male('1', 'Male'),
  female('2', 'Female');

  const Gender(this.code, this.label);

  /// The value of the API's gender_idx.
  final String code;
  final String label;
}

/// The optional fields may be blank.
class CreateDoctorParams extends Equatable {
  final String masterId;
  final String childId;
  final String fullName;
  final Gender? gender;
  final String degrees;
  final String speciality;
  final String chamber;
  final String mobile;

  const CreateDoctorParams({
    required this.masterId,
    required this.childId,
    required this.fullName,
    this.gender,
    this.degrees = '',
    this.speciality = '',
    this.chamber = '',
    this.mobile = '',
  });

  @override
  List<Object?> get props => [
    masterId,
    childId,
    fullName,
    gender,
    degrees,
    speciality,
    chamber,
    mobile,
  ];
}
