import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctor.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_rx_history.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/review_rx.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'rx_history_event.dart';
part 'rx_history_state.dart';

class RxHistoryBloc extends Bloc<RxHistoryEvent, RxHistoryState> {
  RxHistoryBloc({
    required this._getRxHistory,
    required this._getDoctor,
    required this._reviewRx,
  }) : super(const RxHistoryState()) {
    on<RxHistoryRequested>(_onRequested);
    on<RxHistoryNextPageRequested>(_onNextPageRequested);
    on<RxHistorySelectionToggled>(_onSelectionToggled);
    on<RxHistoryAllSelectionToggled>(_onAllSelectionToggled);
    on<RxHistorySelectionCleared>(
      (event, emit) => emit(state.copyWith(selected: const {})),
    );
    on<RxHistoryReviewed>(_onReviewed);
  }

  static const _pageSize = 20;

  final GetRxHistory _getRxHistory;
  final GetDoctor _getDoctor;
  final ReviewRx _reviewRx;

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
    var filter = event.filter ?? state.filter;
    emit(
      filter == state.filter
          ? state.copyWith(status: RxHistoryStatus.loading)
          // Without the entries, because they are for the other filter
          : RxHistoryState(filter: filter, reviewing: state.reviewing),
    );

    // The doctor is missing when the page was opened without it, such as
    // from the rm's list. It is only shown, so the entries don't wait for it.
    final doctorId = filter.doctorId;
    final doctorResult = filter.doctor == null && doctorId != null
        ? _getDoctor(doctorId)
        : null;

    final result = await _getRxHistory(_params(1));
    final doctor = (await doctorResult)?.fold((_) => null, (doctor) => doctor);
    if (request != _request) return;
    if (doctor != null) filter = filter.withDoctor(doctor);
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: RxHistoryStatus.failed,
          message: failure.message,
          filter: filter,
        ),
        (page) => RxHistoryState(
          status: RxHistoryStatus.loaded,
          filter: filter,
          entries: page.entries,
          hasNext: page.hasNext,
          // Those that are still pending stay selected
          selected: {
            for (final rx in page.entries)
              if (rx.status == RxStatus.pending &&
                  state.selected.contains(rx.id))
                rx.id,
          },
          reviewing: state.reviewing,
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

  void _onSelectionToggled(
    RxHistorySelectionToggled event,
    Emitter<RxHistoryState> emit,
  ) {
    if (!state.selectable.any((rx) => rx.id == event.id)) return;
    final selected = {...state.selected};
    if (!selected.remove(event.id)) selected.add(event.id);
    emit(state.copyWith(selected: selected));
  }

  void _onAllSelectionToggled(
    RxHistoryAllSelectionToggled event,
    Emitter<RxHistoryState> emit,
  ) {
    final all = state.selectable.map((rx) => rx.id).toSet();
    emit(
      state.copyWith(
        selected: state.selected.containsAll(all) ? const {} : all,
      ),
    );
  }

  Future<void> _onReviewed(
    RxHistoryReviewed event,
    Emitter<RxHistoryState> emit,
  ) async {
    final ids = event.ids
        .where((id) => !state.reviewing.contains(id))
        .toSet()
        .toList();
    if (ids.isEmpty) return;
    emit(state.copyWith(reviewing: {...state.reviewing, ...ids}));

    final result = await _reviewRx(
      ReviewRxParams(ids: ids, status: event.status),
    );
    final reviewing = {...state.reviewing}..removeAll(ids);
    emit(
      result.fold(
        (failure) => state.copyWith(
          reviewing: reviewing,
          notice: RxReviewNotice(failure.message, failed: true),
        ),
        (saved) {
          final byId = {for (final rx in saved) rx.id: rx};
          final count = saved.length;
          final what = event.status == RxStatus.approved
              ? 'approved'
              : 'rejected';
          return state.copyWith(
            entries: [for (final rx in state.entries) byId[rx.id] ?? rx],
            selected: {...state.selected}..removeAll(ids),
            reviewing: reviewing,
            notice: RxReviewNotice(
              count == 1 ? 'Rx entry $what' : '$count Rx entries $what',
            ),
          );
        },
      ),
    );
  }
}
