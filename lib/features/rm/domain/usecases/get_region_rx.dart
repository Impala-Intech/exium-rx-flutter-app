import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/repositories/rm_repository.dart';

class RegionRxParams {
  final RegionRxFilter filter;
  final int page;
  final int size;

  const RegionRxParams({
    required this.filter,
    required this.page,
    required this.size,
  });
}

class GetRegionRx implements Usecase<RegionRxPage, RegionRxParams> {
  const GetRegionRx(this._repository);

  final RmRepository _repository;

  @override
  Future<Either<Failure, RegionRxPage>> call(RegionRxParams params) =>
      _repository.getRegionRx(
        params.filter,
        page: params.page,
        size: params.size,
      );
}
