import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/error/guard.dart';
import 'package:exium_rx_app/features/rm/data/datasources/rm_remote_data_source.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/repositories/rm_repository.dart';

class RmRepositoryImpl implements RmRepository {
  const RmRepositoryImpl(this._remote);

  final RmRemoteDataSource _remote;

  @override
  Future<Either<Failure, RegionRxPage>> getRegionRx(
    RegionRxFilter filter, {
    required int page,
    required int size,
  }) => guard(() => _remote.getRegionRx(filter, page: page, size: size));

  @override
  Future<Either<Failure, ColleagueDoctorsPage>> getColleagueDoctors(
    RegionRxFilter filter, {
    required int page,
    required int size,
  }) =>
      guard(() => _remote.getColleagueDoctors(filter, page: page, size: size));
}
