part of 'doctor_picker_bloc.dart';

sealed class DoctorPickerEvent extends Equatable {
  const DoctorPickerEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page of the doctors that match [search], or of all doctors
/// when it is empty.
class DoctorPickerRequested extends DoctorPickerEvent {
  const DoctorPickerRequested({this.search = ''});

  final String search;

  @override
  List<Object?> get props => [search];
}

class DoctorPickerNextPageRequested extends DoctorPickerEvent {
  const DoctorPickerNextPageRequested();
}
