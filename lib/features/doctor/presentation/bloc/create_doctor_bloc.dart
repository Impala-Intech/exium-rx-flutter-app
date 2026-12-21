import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'create_doctor_event.dart';
part 'create_doctor_state.dart';

class CreateDoctorBloc extends Bloc<CreateDoctorEvent, CreateDoctorState> {
  CreateDoctorBloc(this._createDoctor) : super(const CreateDoctorInitial()) {
    on<CreateDoctorSubmitted>(_onSubmitted);
  }

  final CreateDoctor _createDoctor;

  Future<void> _onSubmitted(
    CreateDoctorSubmitted event,
    Emitter<CreateDoctorState> emit,
  ) async {
    if (state is CreateDoctorInProgress) return;
    emit(const CreateDoctorInProgress());

    final result = await _createDoctor(event.params);
    emit(
      result.fold(
        (failure) => CreateDoctorFailed(failure.message),
        (_) => const CreateDoctorSucceeded(),
      ),
    );
  }
}
