import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

/// One doctor the user has access to, by id.
class GetDoctor implements Usecase<DoctorEntity, int> {
  const GetDoctor(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, DoctorEntity>> call(int id) =>
      _repository.getDoctor(id);
}
