import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_doctors.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_region_rx.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'colleague_doctors_event.dart';
part 'colleague_doctors_state.dart';

class ColleagueDoctorsBloc
    extends Bloc<ColleagueDoctorsEvent, ColleagueDoctorsState> {
  ColleagueDoctorsBloc(this._getColleagueDoctors)
    : super(const ColleagueDoctorsState()) {
    on<ColleagueDoctorsRequested>(_onRequested);
    on<ColleagueDoctorsNextPageRequested>(_onNextPageRequested);
  }

  static const _pageSize = 20;

  final GetColleagueDoctors _getColleagueDoctors;

  // Events run side by side. A response is dropped when the list was
  // requested again in the meantime.
  int _request = 0;
  bool _isLoadingNextPage = false;

  Future<void> _onRequested(
    ColleagueDoctorsRequested event,
    Emitter<ColleagueDoctorsState> emit,
  ) async {
    final request = ++_request;
    _isLoadingNextPage = false;
    final filter = event.filter ?? state.filter;
    emit(
      filter == state.filter
          ? state.copyWith(status: ColleagueDoctorsStatus.loading)
          // Without the doctors, because they are for the other filter
          : ColleagueDoctorsState(filter: filter),
    );

    final result = await _getColleagueDoctors(_params(1));
    if (request != _request) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: ColleagueDoctorsStatus.failed,
          message: failure.message,
        ),
        (page) => ColleagueDoctorsState(
          status: ColleagueDoctorsStatus.loaded,
          filter: filter,
          doctors: page.doctors,
          hasNext: page.hasNext,
          totalCount: page.totalCount,
        ),
      ),
    );
  }

  RegionRxParams _params(int page) =>
      RegionRxParams(filter: state.filter, page: page, size: _pageSize);

  Future<void> _onNextPageRequested(
    ColleagueDoctorsNextPageRequested event,
    Emitter<ColleagueDoctorsState> emit,
  ) async {
    if (state.status != ColleagueDoctorsStatus.loaded ||
        !state.hasNext ||
        _isLoadingNextPage) {
      return;
    }
    final request = _request;
    final page = state.page + 1;
    _isLoadingNextPage = true;
    emit(state.copyWith(nextPageFailed: false));

    final result = await _getColleagueDoctors(_params(page));
    if (request != _request) return;
    _isLoadingNextPage = false;
    emit(
      result.fold(
        (_) => state.copyWith(nextPageFailed: true),
        (next) => state.copyWith(
          doctors: [...state.doctors, ...next.doctors],
          page: page,
          hasNext: next.hasNext,
          totalCount: next.totalCount,
        ),
      ),
    );
  }
}
