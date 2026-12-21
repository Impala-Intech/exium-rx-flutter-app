import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class DoctorSearchField extends StatefulWidget {
  const DoctorSearchField({super.key});

  @override
  State<DoctorSearchField> createState() => _DoctorSearchFieldState();
}

class _DoctorSearchFieldState extends State<DoctorSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    context.read<DoctorListBloc>().add(DoctorListSearched(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.full),
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    return TextField(
      controller: _controller,
      // Small enough for the whole hint on most phones
      style: theme.textTheme.bodyMedium?.copyWith(letterSpacing: 0),
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _search(),
      // Clearing the field shows all doctors again
      onChanged: (value) {
        if (value.isEmpty) {
          context.read<DoctorListBloc>().add(const DoctorListSearched(''));
        }
      },
      decoration: InputDecoration(
        hintText: 'Search by name, master ID, child ID',
        hintMaxLines: 1,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.outline, width: 1.5),
        ),
        prefixIcon: Icon(Icons.search_rounded, color: colors.outline),
        suffixIcon: IconButton(
          tooltip: 'Search',
          onPressed: _search,
          icon: Icon(
            Icons.arrow_forward_rounded,
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
