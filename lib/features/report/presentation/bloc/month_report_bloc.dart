import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';
import 'package:exium_rx_app/features/report/domain/usecases/get_month_report.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'month_report_event.dart';
part 'month_report_state.dart';

/// The Rx count of each doctor in a month, and optionally in a month to
/// compare with.
class MonthReportBloc extends Bloc<MonthReportEvent, MonthReportState> {
  /// With [requiresColleague], nothing is loaded until a colleague is chosen.
  MonthReportBloc(
    this._getMonthReport, {
    required DateTime month,
    this.requiresColleague = false,
  }) : super(MonthReportState(filter: MonthReportFilter(month: month))) {
    on<MonthReportRequested>(_onRequested);
  }

  final GetMonthReport _getMonthReport;
  final bool requiresColleague;

  // Events run side by side. A response is dropped when the report was
  // requested again in the meantime.
  int _request = 0;

  Future<void> _onRequested(
    MonthReportRequested event,
    Emitter<MonthReportState> emit,
  ) async {
    final request = ++_request;
    final filter = event.filter ?? state.filter;
    if (requiresColleague && filter.colleague == null) {
      emit(MonthReportState(filter: filter, status: MonthReportStatus.idle));
      return;
    }
    emit(
      filter == state.filter
          ? state.copyWith(status: MonthReportStatus.loading)
          // Without the report, because it is for the other filter
          : MonthReportState(filter: filter),
    );

    final result = await _getMonthReport(
      MonthReportParams(
        month: filter.month,
        compareMonth: filter.compareMonth,
        userId: filter.colleague?.userId,
      ),
    );
    if (request != _request) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: MonthReportStatus.failed,
          message: failure.message,
        ),
        (report) => MonthReportState(
          status: MonthReportStatus.loaded,
          filter: filter,
          report: report,
        ),
      ),
    );
  }
}
