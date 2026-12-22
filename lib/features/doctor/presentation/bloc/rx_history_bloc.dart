import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_rx_history.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'rx_history_event.dart';
part 'rx_history_state.dart';

class RxHistoryBloc extends Bloc<RxHistoryEvent, RxHistoryState> {
  RxHistoryBloc(this._getRxHistory) : super(const RxHistoryState()) {
    on<RxHistoryRequested>(_onRequested);
    on<RxHistoryNextPageRequested>(_onNextPageRequested);
  }

  static const _pageSize = 20;

  final GetRxHistory _getRxHistory;

  // Events run side by side. A response is dropped when the list was
  // requested again in the meantime.
  int _request = 0;
  bool _isLoadingNextPage = false;

  Future<void> _onRequested(
    RxHistoryRequested event,
    Emitter<RxHistoryState> emit,
  ) async {
    final request = ++_request;
    _isLoadingNextPage = false;
    final filter = event.filter ?? state.filter;
    emit(
      filter == state.filter
          ? state.copyWith(status: RxHistoryStatus.loading)
          // Without the entries, because they are for the other filter
          : RxHistoryState(filter: filter),
    );

    final result = await _getRxHistory(_params(1));
    if (request != _request) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: RxHistoryStatus.failed,
          message: failure.message,
        ),
        (page) => RxHistoryState(
          status: RxHistoryStatus.loaded,
          filter: filter,
          entries: page.entries,
          hasNext: page.hasNext,
        ),
      ),
    );
  }

  QueryParams _params(int page) => QueryParams(
    page: page,
    size: _pageSize,
    doctorId: state.filter.doctorId,
    from: state.filter.from,
    to: state.filter.to,
  );

  Future<void> _onNextPageRequested(
    RxHistoryNextPageRequested event,
    Emitter<RxHistoryState> emit,
  ) async {
    if (state.status != RxHistoryStatus.loaded ||
        !state.hasNext ||
        _isLoadingNextPage) {
      return;
    }
    final request = _request;
    final page = state.page + 1;
    _isLoadingNextPage = true;
    emit(state.copyWith(nextPageFailed: false));

    final result = await _getRxHistory(_params(page));
    if (request != _request) return;
    _isLoadingNextPage = false;
    emit(
      result.fold(
        (_) => state.copyWith(nextPageFailed: true),
        (next) => state.copyWith(
          entries: [...state.entries, ...next.entries],
          page: page,
          hasNext: next.hasNext,
        ),
      ),
    );
  }
}
