part of 'colleague_doctors_bloc.dart';

sealed class ColleagueDoctorsEvent extends Equatable {
  const ColleagueDoctorsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page again.
class ColleagueDoctorsRequested extends ColleagueDoctorsEvent {
  const ColleagueDoctorsRequested({this.filter});

  /// Null keeps the current filter.
  final RegionRxFilter? filter;

  @override
  List<Object?> get props => [filter];
}

class ColleagueDoctorsNextPageRequested extends ColleagueDoctorsEvent {
  const ColleagueDoctorsNextPageRequested();
}

/// Selects or unselects a doctor with pending entries.
class ColleagueDoctorsSelectionToggled extends ColleagueDoctorsEvent {
  const ColleagueDoctorsSelectionToggled(this.doctorId);

  final int doctorId;

  @override
  List<Object?> get props => [doctorId];
}

/// Selects every loaded doctor with pending entries, or unselects them all.
class ColleagueDoctorsAllSelectionToggled extends ColleagueDoctorsEvent {
  const ColleagueDoctorsAllSelectionToggled();
}

class ColleagueDoctorsSelectionCleared extends ColleagueDoctorsEvent {
  const ColleagueDoctorsSelectionCleared();
}

/// Approves the pending entries of [doctors], which don't have to be loaded in
/// the list.
class ColleagueDoctorsAllApproved extends ColleagueDoctorsEvent {
  const ColleagueDoctorsAllApproved(this.doctors);

  final List<ColleagueDoctor> doctors;

  @override
  List<Object?> get props => [doctors];
}

/// Approves the pending entries of the doctors.
class ColleagueDoctorsApproved extends ColleagueDoctorsEvent {
  const ColleagueDoctorsApproved(this.doctorIds);

  final Set<int> doctorIds;

  @override
  List<Object?> get props => [doctorIds];
}
