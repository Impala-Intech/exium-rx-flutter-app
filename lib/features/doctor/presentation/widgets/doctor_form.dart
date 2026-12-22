import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/submit_button.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Pops with true when the doctor is saved. Needs a [CreateDoctorBloc] above it.
class DoctorForm extends StatefulWidget {
  const DoctorForm({super.key});

  @override
  State<DoctorForm> createState() => _DoctorFormState();
}

class _DoctorFormState extends State<DoctorForm> {
  final _formKey = GlobalKey<FormState>();
  final _childId = TextEditingController();
  final _masterId = TextEditingController();
  final _fullName = TextEditingController();
  final _degrees = TextEditingController();
  final _speciality = TextEditingController();
  final _chamber = TextEditingController();
  final _mobile = TextEditingController();
  Gender? _gender;

  @override
  void dispose() {
    _childId.dispose();
    _masterId.dispose();
    _fullName.dispose();
    _degrees.dispose();
    _speciality.dispose();
    _chamber.dispose();
    _mobile.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<CreateDoctorBloc>().add(
      CreateDoctorSubmitted(
        CreateDoctorParams(
          childId: _childId.text.trim(),
          masterId: _masterId.text.trim(),
          fullName: _fullName.text.trim(),
          gender: _gender,
          degrees: _degrees.text.trim(),
          speciality: _speciality.text.trim(),
          chamber: _chamber.text.trim(),
          mobile: _mobile.text.trim(),
        ),
      ),
    );
  }

  // The limits are the same as doctorSchema in the API
  Widget _field(
    TextEditingController controller,
    String label, {
    required int max,
    bool isRequired = false,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.words,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(labelText: isRequired ? '$label *' : label),
      validator: (value) {
        final length = value?.trim().length ?? 0;
        if (isRequired && length == 0) return '$label is required';
        if (length > max) return '$label must be at most $max characters';
        return null;
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreateDoctorBloc, CreateDoctorState>(
      listenWhen: (_, state) => state is CreateDoctorSucceeded,
      listener: (context, _) => Navigator.of(context).pop(true),
      builder: (context, state) => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(
              _childId,
              'Chamber ID',
              max: 8,
              isRequired: true,
              capitalization: TextCapitalization.characters,
            ),
            _field(
              _masterId,
              'Master ID',
              max: 8,
              isRequired: true,
              capitalization: TextCapitalization.characters,
            ),
            _field(_fullName, 'Doctor name', max: 200, isRequired: true),
            DropdownButtonFormField<Gender>(
              initialValue: _gender,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: [
                for (final gender in Gender.values)
                  DropdownMenuItem(value: gender, child: Text(gender.label)),
              ],
              onChanged: (gender) => _gender = gender,
            ),
            const SizedBox(height: AppSpacing.md),
            _field(_degrees, 'Degrees', max: 150),
            _field(_speciality, 'Speciality', max: 50),
            _field(_chamber, 'Chamber', max: 200),
            _field(
              _mobile,
              'Mobile',
              max: 14,
              keyboardType: TextInputType.phone,
            ),
            if (state case CreateDoctorFailed(:final message))
              SheetError(message),
            SubmitButton(
              label: 'Save doctor',
              isLoading: state is CreateDoctorInProgress,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
