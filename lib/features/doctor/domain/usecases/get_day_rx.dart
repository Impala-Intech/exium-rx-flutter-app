import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

class GetDayRx implements Usecase<List<RxEntity>, DateTime> {
  const GetDayRx(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, List<RxEntity>>> call(DateTime date) =>
      _repository.getDayRx(date);
}
