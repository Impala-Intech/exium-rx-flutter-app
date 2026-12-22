import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

class GetDoctorsRx implements Usecase<DoctorRxPage, QueryParams> {
  const GetDoctorsRx(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, DoctorRxPage>> call(QueryParams params) =>
      _repository.getDoctorsRx(params);
}
