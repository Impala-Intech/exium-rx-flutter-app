import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/error/guard.dart';
import 'package:exium_rx_app/features/report/data/datasources/report_remote_data_source.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';
import 'package:exium_rx_app/features/report/domain/repositories/report_repository.dart';

class ReportRepositoryImpl implements ReportRepository {
  const ReportRepositoryImpl(this._remote);

  final ReportRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Colleague>>> getColleagues() =>
      guard(_remote.getColleagues);

  @override
  Future<Either<Failure, MonthReport>> getMonthReport({
    required DateTime month,
    DateTime? compareMonth,
    String? userId,
  }) => guard(
    () => _remote.getMonthReport(
      month: month,
      compareMonth: compareMonth,
      userId: userId,
    ),
  );
}
