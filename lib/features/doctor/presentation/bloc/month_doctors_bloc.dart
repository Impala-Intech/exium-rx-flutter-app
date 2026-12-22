import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctors_rx.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'month_doctors_event.dart';
part 'month_doctors_state.dart';

/// The Rx count of each doctor in one month.
class MonthDoctorsBloc extends Bloc<MonthDoctorsEvent, MonthDoctorsState> {
  MonthDoctorsBloc(this._getDoctorsRx, {required this.month})
    : super(const MonthDoctorsState()) {
    on<MonthDoctorsRequested>(_onRequested);
    on<MonthDoctorsNextPageRequested>(_onNextPageRequested);
  }

  static const _pageSize = 20;

  final GetDoctorsRx _getDoctorsRx;

  /// The 1st of the month.
  final DateTime month;

  // Events run side by side. A response is dropped when the list was
  // requested again in the meantime.
  int _request = 0;
  bool _isLoadingNextPage = false;

  QueryParams _params(int page) => QueryParams(
    page: page,
    size: _pageSize,
    from: month,
    // The day before the 1st of the next month
    to: DateTime(month.year, month.month + 1, 0),
  );

  Future<void> _onRequested(
    MonthDoctorsRequested event,
    Emitter<MonthDoctorsState> emit,
  ) async {
    final request = ++_request;
    _isLoadingNextPage = false;
    emit(state.copyWith(status: MonthDoctorsStatus.loading));

    final result = await _getDoctorsRx(_params(1));
    if (request != _request) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: MonthDoctorsStatus.failed,
          message: failure.message,
        ),
        (page) => MonthDoctorsState(
          status: MonthDoctorsStatus.loaded,
          doctors: page.doctors,
          hasNext: page.hasNext,
        ),
      ),
    );
  }

  Future<void> _onNextPageRequested(
    MonthDoctorsNextPageRequested event,
    Emitter<MonthDoctorsState> emit,
  ) async {
    if (state.status != MonthDoctorsStatus.loaded ||
        !state.hasNext ||
        _isLoadingNextPage) {
      return;
    }
    final request = _request;
    final page = state.page + 1;
    _isLoadingNextPage = true;
    emit(state.copyWith(nextPageFailed: false));

    final result = await _getDoctorsRx(_params(page));
    if (request != _request) return;
    _isLoadingNextPage = false;
    emit(
      result.fold(
        (_) => state.copyWith(nextPageFailed: true),
        (next) => state.copyWith(
          doctors: [...state.doctors, ...next.doctors],
          page: page,
          hasNext: next.hasNext,
        ),
      ),
    );
  }
}
