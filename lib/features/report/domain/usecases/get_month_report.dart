import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';
import 'package:exium_rx_app/features/report/domain/repositories/report_repository.dart';

class MonthReportParams extends Equatable {
  /// The 1st of each month.
  final DateTime month;
  final DateTime? compareMonth;

  /// Null for all the user may see.
  final String? userId;

  const MonthReportParams({
    required this.month,
    this.compareMonth,
    this.userId,
  });

  @override
  List<Object?> get props => [month, compareMonth, userId];
}

class GetMonthReport implements Usecase<MonthReport, MonthReportParams> {
  const GetMonthReport(this._repository);

  final ReportRepository _repository;

  @override
  Future<Either<Failure, MonthReport>> call(MonthReportParams params) =>
      _repository.getMonthReport(
        month: params.month,
        compareMonth: params.compareMonth,
        userId: params.userId,
      );
}
