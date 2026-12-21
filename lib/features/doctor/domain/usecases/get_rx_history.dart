import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

class GetRxHistory implements Usecase<RxPage, QueryParams> {
  const GetRxHistory(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, RxPage>> call(QueryParams params) =>
      _repository.getRxHistory(params);
}
