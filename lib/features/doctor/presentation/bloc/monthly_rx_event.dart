part of 'monthly_rx_bloc.dart';

sealed class MonthlyRxEvent extends Equatable {
  const MonthlyRxEvent();

  @override
  List<Object?> get props => [];
}

class MonthlyRxRequested extends MonthlyRxEvent {
  const MonthlyRxRequested({this.doctor});

  /// Null keeps the current doctor.
  final DoctorEntity? doctor;

  @override
  List<Object?> get props => [doctor];
}
