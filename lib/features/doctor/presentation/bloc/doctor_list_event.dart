part of 'doctor_list_bloc.dart';

sealed class DoctorListEvent extends Equatable {
  const DoctorListEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page again, with the same search and day.
class DoctorListRequested extends DoctorListEvent {
  const DoctorListRequested();
}

class DoctorListSearched extends DoctorListEvent {
  final String search;

  const DoctorListSearched(this.search);

  @override
  List<Object?> get props => [search];
}

class DoctorListDayChanged extends DoctorListEvent {
  final RxDay day;

  const DoctorListDayChanged(this.day);

  @override
  List<Object?> get props => [day];
}

class DoctorListNextPageRequested extends DoctorListEvent {
  const DoctorListNextPageRequested();
}

/// The user entered the total [quantity] of a doctor for the selected day. It
/// shows at once and is saved after [DoctorListBloc.saveDelay].
class DoctorListQuantityChanged extends DoctorListEvent {
  final int doctorId;

  /// Null drops a change that is not saved yet.
  final int? quantity;

  const DoctorListQuantityChanged({
    required this.doctorId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [doctorId, quantity];
}
