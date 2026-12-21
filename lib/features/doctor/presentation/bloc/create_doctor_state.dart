part of 'create_doctor_bloc.dart';

sealed class CreateDoctorState extends Equatable {
  const CreateDoctorState();

  @override
  List<Object?> get props => [];
}

class CreateDoctorInitial extends CreateDoctorState {
  const CreateDoctorInitial();
}

class CreateDoctorInProgress extends CreateDoctorState {
  const CreateDoctorInProgress();
}

class CreateDoctorSucceeded extends CreateDoctorState {
  const CreateDoctorSucceeded();
}

class CreateDoctorFailed extends CreateDoctorState {
  final String message;

  const CreateDoctorFailed(this.message);

  @override
  List<Object?> get props => [message];
}
