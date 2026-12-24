import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/repositories/rm_repository.dart';

/// Every page of a colleague report, for a download.
class GetAllColleagueDoctors
    implements Usecase<List<ColleagueDoctor>, RegionRxFilter> {
  const GetAllColleagueDoctors(this._repository);

  final RmRepository _repository;

  /// The most the API sends at once.
  static const _pageSize = 100;

  /// Stops a report that never ends: 10,000 doctors.
  static const _maxPages = 100;

  @override
  Future<Either<Failure, List<ColleagueDoctor>>> call(
    RegionRxFilter filter,
  ) async {
    final doctors = <ColleagueDoctor>[];
    for (var page = 1; page <= _maxPages; page++) {
      final result = await _repository.getColleagueDoctors(
        filter,
        page: page,
        size: _pageSize,
      );
      // Either is not sealed, so a switch on it would not be exhaustive
      final failure = result.fold((failure) => failure, (_) => null);
      if (failure != null) return Left(failure);
      final next = result.getOrElse(() => throw StateError('No page'));
      doctors.addAll(next.doctors);
      if (!next.hasNext) return Right(doctors);
    }
    return Right(doctors);
  }
}
