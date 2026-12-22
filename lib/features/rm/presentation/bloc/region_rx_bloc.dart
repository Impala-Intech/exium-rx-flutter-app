import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_region_rx.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'region_rx_event.dart';
part 'region_rx_state.dart';

class RegionRxBloc extends Bloc<RegionRxEvent, RegionRxState> {
  RegionRxBloc(this._getRegionRx) : super(const RegionRxState()) {
    on<RegionRxRequested>(_onRequested);
    on<RegionRxNextPageRequested>(_onNextPageRequested);
  }

  static const _pageSize = 20;

  final GetRegionRx _getRegionRx;

  // Events run side by side. A response is dropped when the list was
  // requested again in the meantime.
  int _request = 0;
  bool _isLoadingNextPage = false;

  Future<void> _onRequested(
    RegionRxRequested event,
    Emitter<RegionRxState> emit,
  ) async {
    final request = ++_request;
    _isLoadingNextPage = false;
    final filter = event.filter ?? state.filter;
    emit(
      filter == state.filter
          ? state.copyWith(status: RegionRxStatus.loading)
          // Without the entries, because they are for the other filter
          : RegionRxState(filter: filter),
    );

    final result = await _getRegionRx(_params(1));
    if (request != _request) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: RegionRxStatus.failed,
          message: failure.message,
        ),
        (page) => RegionRxState(
          status: RegionRxStatus.loaded,
          filter: filter,
          entries: page.entries,
          hasNext: page.hasNext,
          totalCount: page.totalCount,
        ),
      ),
    );
  }

  RegionRxParams _params(int page) =>
      RegionRxParams(filter: state.filter, page: page, size: _pageSize);

  Future<void> _onNextPageRequested(
    RegionRxNextPageRequested event,
    Emitter<RegionRxState> emit,
  ) async {
    if (state.status != RegionRxStatus.loaded ||
        !state.hasNext ||
        _isLoadingNextPage) {
      return;
    }
    final request = _request;
    final page = state.page + 1;
    _isLoadingNextPage = true;
    emit(state.copyWith(nextPageFailed: false));

    final result = await _getRegionRx(_params(page));
    if (request != _request) return;
    _isLoadingNextPage = false;
    emit(
      result.fold(
        (_) => state.copyWith(nextPageFailed: true),
        (next) => state.copyWith(
          entries: [...state.entries, ...next.entries],
          page: page,
          hasNext: next.hasNext,
          totalCount: next.totalCount,
        ),
      ),
    );
  }
}
