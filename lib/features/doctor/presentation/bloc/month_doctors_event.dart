part of 'month_doctors_bloc.dart';

sealed class MonthDoctorsEvent extends Equatable {
  const MonthDoctorsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page again.
class MonthDoctorsRequested extends MonthDoctorsEvent {
  const MonthDoctorsRequested();
}

class MonthDoctorsNextPageRequested extends MonthDoctorsEvent {
  const MonthDoctorsNextPageRequested();
}
