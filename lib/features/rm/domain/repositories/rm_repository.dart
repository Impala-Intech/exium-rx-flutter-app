import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';

abstract class RmRepository {
  /// The prescriptions of the doctors in the rm's region, newest first.
  Future<Either<Failure, RegionRxPage>> getRegionRx(
    RegionRxFilter filter, {
    required int page,
    required int size,
  });

  /// Every doctor of a colleague, or of all of them, with the total of the
  /// entries that match the filter, highest first. Includes the doctors
  /// without any. The filter's doctor is not used.
  Future<Either<Failure, ColleagueDoctorsPage>> getColleagueDoctors(
    RegionRxFilter filter, {
    required int page,
    required int size,
  });
}
