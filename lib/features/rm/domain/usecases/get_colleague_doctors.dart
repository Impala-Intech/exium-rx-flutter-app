import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/repositories/rm_repository.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_region_rx.dart';

class GetColleagueDoctors
    implements Usecase<ColleagueDoctorsPage, RegionRxParams> {
  const GetColleagueDoctors(this._repository);

  final RmRepository _repository;

  @override
  Future<Either<Failure, ColleagueDoctorsPage>> call(RegionRxParams params) =>
      _repository.getColleagueDoctors(
        params.filter,
        page: params.page,
        size: params.size,
      );
}
