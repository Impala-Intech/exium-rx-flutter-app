import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'doctor_picker_event.dart';
part 'doctor_picker_state.dart';

/// The doctors to choose one from, without their prescriptions.
class DoctorPickerBloc extends Bloc<DoctorPickerEvent, DoctorPickerState> {
  DoctorPickerBloc(this._getDoctors) : super(const DoctorPickerState()) {
    on<DoctorPickerRequested>(_onRequested);
    on<DoctorPickerNextPageRequested>(_onNextPageRequested);
  }

  static const _pageSize = 20;

  final GetDoctors _getDoctors;

  // Events run side by side. A response is dropped when the list was
  // requested again in the meantime.
  int _request = 0;
  bool _isLoadingNextPage = false;

  Future<void> _onRequested(
    DoctorPickerRequested event,
    Emitter<DoctorPickerState> emit,
  ) async {
    final request = ++_request;
    _isLoadingNextPage = false;
    final search = event.search.trim();
    emit(DoctorPickerState(search: search));

    final result = await _getDoctors(
      QueryParams(page: 1, size: _pageSize, search: search),
    );
    if (request != _request) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: DoctorPickerStatus.failed,
          message: failure.message,
        ),
        (page) => state.copyWith(
          status: DoctorPickerStatus.loaded,
          doctors: page.doctors,
          hasNext: page.hasNext,
        ),
      ),
    );
  }

  Future<void> _onNextPageRequested(
    DoctorPickerNextPageRequested event,
    Emitter<DoctorPickerState> emit,
  ) async {
    if (state.status != DoctorPickerStatus.loaded ||
        !state.hasNext ||
        _isLoadingNextPage) {
      return;
    }
    final request = _request;
    final page = state.page + 1;
    _isLoadingNextPage = true;
    emit(state.copyWith(nextPageFailed: false));

    final result = await _getDoctors(
      QueryParams(page: page, size: _pageSize, search: state.search),
    );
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
