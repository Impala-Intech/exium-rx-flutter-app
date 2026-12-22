import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';

abstract class ReportRepository {
  /// The mios under the logged-in manager, by name.
  Future<Either<Failure, List<Colleague>>> getColleagues();

  /// Of the entries of [userId], or of all the user may see when it is null.
  Future<Either<Failure, MonthReport>> getMonthReport({
    required DateTime month,
    DateTime? compareMonth,
    String? userId,
  });
}
