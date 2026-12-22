part of 'month_report_bloc.dart';

sealed class MonthReportEvent extends Equatable {
  const MonthReportEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the report again.
class MonthReportRequested extends MonthReportEvent {
  const MonthReportRequested({this.filter});

  /// Null keeps the current filter.
  final MonthReportFilter? filter;

  @override
  List<Object?> get props => [filter];
}
