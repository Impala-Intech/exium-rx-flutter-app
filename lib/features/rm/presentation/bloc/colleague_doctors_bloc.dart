import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/review_rx.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart'
    show RxReviewNotice;
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_doctors.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_today.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_region_rx.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'colleague_doctors_event.dart';
part 'colleague_doctors_state.dart';

class ColleagueDoctorsBloc
    extends Bloc<ColleagueDoctorsEvent, ColleagueDoctorsState> {
  ColleagueDoctorsBloc({
    required this._getColleagueDoctors,
    required this._getColleagueToday,
    required this._reviewRx,
  }) : super(const ColleagueDoctorsState()) {
    on<ColleagueDoctorsRequested>(_onRequested);
    on<ColleagueDoctorsNextPageRequested>(_onNextPageRequested);
    on<ColleagueDoctorsSelectionToggled>(_onSelectionToggled);
    on<ColleagueDoctorsAllSelectionToggled>(_onAllSelectionToggled);
    on<ColleagueDoctorsSelectionCleared>(
      (event, emit) => emit(state.copyWith(selected: const {})),
    );
    on<ColleagueDoctorsApproved>(
      (event, emit) => _approve(
        state.doctors.where(
          (doctor) => event.doctorIds.contains(doctor.doctorId),
        ),
        emit,
      ),
    );
    on<ColleagueDoctorsAllApproved>(
      (event, emit) => _approve(event.doctors, emit),
    );
  }

  static const _pageSize = 20;

  /// The most entries the API reviews at once.
  static const _maxReviewed = 100;

  final GetColleagueDoctors _getColleagueDoctors;
  final GetColleagueToday _getColleagueToday;
  final ReviewRx _reviewRx;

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
    final colleague = filter.colleague?.colleague;
    // The rest of the filter doesn't change them
    final today = filter.colleague == state.filter.colleague
        ? state.today
        : null;
    final loadsToday =
        colleague != null && (today == null || event.filter == null);
    emit(
      filter == state.filter
          ? state.copyWith(status: ColleagueDoctorsStatus.loading)
          // Without the doctors, because they are for the other filter
          : ColleagueDoctorsState(
              filter: filter,
              today: today,
              // The status doesn't change them
              statusCounts:
                  filter.withStatus(null) == state.filter.withStatus(null)
                  ? state.statusCounts
                  : null,
              approving: state.approving,
            ),
    );

    final (todayResult, result) = await (
      loadsToday
          ? _getColleagueToday(colleague)
          : Future<Either<Failure, ColleagueToday?>>.value(Right(today)),
      _getColleagueDoctors(_params(1)),
    ).wait;
    if (request != _request) return;
    emit(
      todayResult.fold(
        _failed,
        (today) => result.fold(
          _failed,
          (page) => ColleagueDoctorsState(
            status: ColleagueDoctorsStatus.loaded,
            filter: filter,
            doctors: page.doctors,
            hasNext: page.hasNext,
            totalCount: page.totalCount,
            statusCounts: page.statusCounts,
            today: today,
            // Those that still have pending entries stay selected
            selected: {
              for (final doctor in page.doctors)
                if (doctor.pending.isNotEmpty &&
                    state.selected.contains(doctor.doctorId))
                  doctor.doctorId,
            },
            approving: state.approving,
          ),
        ),
      ),
    );
  }

  ColleagueDoctorsState _failed(Failure failure) => state.copyWith(
    status: ColleagueDoctorsStatus.failed,
    message: failure.message,
  );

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
          statusCounts: next.statusCounts,
        ),
      ),
    );
  }

  void _onSelectionToggled(
    ColleagueDoctorsSelectionToggled event,
    Emitter<ColleagueDoctorsState> emit,
  ) {
    final id = event.doctorId;
    if (!state.selectable.any((doctor) => doctor.doctorId == id)) return;
    final selected = {...state.selected};
    if (!selected.remove(id)) selected.add(id);
    emit(state.copyWith(selected: selected));
  }

  void _onAllSelectionToggled(
    ColleagueDoctorsAllSelectionToggled event,
    Emitter<ColleagueDoctorsState> emit,
  ) {
    final all = {for (final doctor in state.selectable) doctor.doctorId};
    emit(
      state.copyWith(
        selected: state.selected.containsAll(all) ? const {} : all,
      ),
    );
  }

  Future<void> _approve(
    Iterable<ColleagueDoctor> from,
    Emitter<ColleagueDoctorsState> emit,
  ) async {
    final doctors = from.where(state.canApprove).toList();
    if (doctors.isEmpty) return;
    final doctorIds = {for (final doctor in doctors) doctor.doctorId};
    final ids = [
      for (final doctor in doctors)
        for (final rx in doctor.pending) rx.id,
    ];
    emit(state.copyWith(approving: {...state.approving, ...doctorIds}));

    final approved = <int>{};
    Failure? failure;
    for (
      var start = 0;
      start < ids.length && failure == null;
      start += _maxReviewed
    ) {
      final some = ids.skip(start).take(_maxReviewed).toList();
      final result = await _reviewRx(
        ReviewRxParams(ids: some, status: RxStatus.approved),
      );
      result.fold((error) => failure = error, (_) => approved.addAll(some));
    }

    final count = approved.length;
    final counts = state.statusCounts;
    emit(
      state.copyWith(
        doctors: [
          for (final doctor in state.doctors) doctor.withApproved(approved),
        ],
        statusCounts: counts == null
            ? null
            : {
                ...counts,
                RxStatus.pending: max(
                  0,
                  (counts[RxStatus.pending] ?? 0) - count,
                ),
                RxStatus.approved: (counts[RxStatus.approved] ?? 0) + count,
              },
        // After a failure they stay selected, to try again
        selected: failure == null
            ? state.selected.difference(doctorIds)
            : state.selected,
        approving: state.approving.difference(doctorIds),
        notice: switch (failure) {
          null => RxReviewNotice(
            count == 1 ? 'Rx entry approved' : '$count Rx entries approved',
          ),
          final error => RxReviewNotice(
            count == 0
                ? error.message
                : 'Only $count of ${ids.length} approved. ${error.message}',
            failed: true,
          ),
        },
      ),
    );
    // The approved ones no longer match the filter, or the list that is
    // loading may be from before the approval
    if (count > 0 &&
        (state.filter.status == RxStatus.pending ||
            state.status == ColleagueDoctorsStatus.loading)) {
      add(const ColleagueDoctorsRequested());
    }
  }
}
