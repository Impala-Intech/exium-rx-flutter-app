import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

class GetDoctors implements Usecase<DoctorPage, QueryParams> {
  const GetDoctors(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, DoctorPage>> call(QueryParams params) =>
      _repository.getDoctors(params);
}
