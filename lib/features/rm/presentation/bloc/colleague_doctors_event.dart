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
