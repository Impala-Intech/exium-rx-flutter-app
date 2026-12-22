part of 'month_report_bloc.dart';

/// [idle] is waiting for a colleague to be chosen.
enum MonthReportStatus { idle, loading, loaded, failed }

class MonthReportFilter extends Equatable {
  /// The 1st of each month.
  final DateTime month;

  /// Null when not comparing.
  final DateTime? compareMonth;

  /// Null when none was chosen, or when the report is the user's own.
  final ColleagueChoice? colleague;

  const MonthReportFilter({
    required this.month,
    this.compareMonth,
    this.colleague,
  });

  MonthReportFilter withMonth(DateTime month) => MonthReportFilter(
    month: month,
    compareMonth: compareMonth,
    colleague: colleague,
  );

  /// Null stops comparing.
  MonthReportFilter withCompareMonth(DateTime? compareMonth) =>
      MonthReportFilter(
        month: month,
        compareMonth: compareMonth,
        colleague: colleague,
      );

  MonthReportFilter withColleague(ColleagueChoice colleague) =>
      MonthReportFilter(
        month: month,
        compareMonth: compareMonth,
        colleague: colleague,
      );

  @override
  List<Object?> get props => [month, compareMonth, colleague];
}

class MonthReportState extends Equatable {
  final MonthReportStatus status;
  final MonthReportFilter filter;

  /// Why the report couldn't be loaded.
  final String? message;

  /// Kept while it is refreshed.
  final MonthReport? report;

  const MonthReportState({
    this.status = MonthReportStatus.loading,
    required this.filter,
    this.message,
    this.report,
  });

  /// [message] is cleared when it is left out.
  MonthReportState copyWith({MonthReportStatus? status, String? message}) =>
      MonthReportState(
        status: status ?? this.status,
        filter: filter,
        message: message,
        report: report,
      );

  @override
  List<Object?> get props => [status, filter, message, report];
}
