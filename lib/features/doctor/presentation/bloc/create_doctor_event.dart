part of 'create_doctor_bloc.dart';

sealed class CreateDoctorEvent extends Equatable {
  const CreateDoctorEvent();

  @override
  List<Object?> get props => [];
}

class CreateDoctorSubmitted extends CreateDoctorEvent {
  final CreateDoctorParams params;

  const CreateDoctorSubmitted(this.params);

  @override
  List<Object?> get props => [params];
}
