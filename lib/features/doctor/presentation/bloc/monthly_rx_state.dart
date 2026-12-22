part of 'monthly_rx_bloc.dart';

enum MonthlyRxStatus { loading, loaded, failed }

class MonthlyRxState extends Equatable {
  final MonthlyRxStatus status;

  /// Null for all doctors, or when none is selected yet.
  final DoctorEntity? doctor;

  /// Newest first. Kept while they are refreshed.
  final List<MonthRx> months;

  /// Why the months couldn't be loaded.
  final String? message;

  const MonthlyRxState({
    this.status = MonthlyRxStatus.loading,
    this.doctor,
    this.months = const [],
    this.message,
  });

  @override
  List<Object?> get props => [status, doctor, months, message];
}
