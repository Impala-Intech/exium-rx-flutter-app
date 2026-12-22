import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_monthly_rx.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'monthly_rx_event.dart';
part 'monthly_rx_state.dart';

/// The Rx count of each month, of all doctors.
class MonthlyRxBloc extends Bloc<MonthlyRxEvent, MonthlyRxState> {
  MonthlyRxBloc(this._getMonthlyRx) : super(const MonthlyRxState()) {
    on<MonthlyRxRequested>(_onRequested);
  }

  final GetMonthlyRx _getMonthlyRx;

  // Events run side by side. A response is dropped when the months were
  // requested again in the meantime.
  int _request = 0;

  Future<void> _onRequested(
    MonthlyRxRequested event,
    Emitter<MonthlyRxState> emit,
  ) async {
    final request = ++_request;
    final doctor = event.doctor ?? state.doctor;
    emit(
      MonthlyRxState(
        doctor: doctor,
        // Not those of another doctor
        months: doctor == state.doctor ? state.months : const [],
      ),
    );

    final result = await _getMonthlyRx(doctor?.id);
    if (request != _request) return;
    emit(
      result.fold(
        (failure) => MonthlyRxState(
          status: MonthlyRxStatus.failed,
          doctor: doctor,
          message: failure.message,
        ),
        (months) => MonthlyRxState(
          status: MonthlyRxStatus.loaded,
          doctor: doctor,
          months: months,
        ),
      ),
    );
  }
}

/// The Rx count of each month, of one doctor. A type of its own, because both
/// are provided above the tabs.
class DoctorMonthlyRxBloc extends MonthlyRxBloc {
  DoctorMonthlyRxBloc(super.getMonthlyRx);
}
