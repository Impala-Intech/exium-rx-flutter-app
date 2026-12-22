import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_search_field.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet to choose a doctor. Null when it is dismissed.
Future<DoctorEntity?> showDoctorPicker(
  BuildContext context, {
  required DoctorPickerBloc Function() createBloc,
  int? selectedId,
}) => showModalBottomSheet<DoctorEntity>(
  context: context,
  isScrollControlled: true,
  // Above the tabs
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (context) => Padding(
    // Above the keyboard
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: FractionallySizedBox(
      heightFactor: 0.9,
      child: BlocProvider(
        create: (_) => createBloc()..add(const DoctorPickerRequested()),
        child: _DoctorPicker(selectedId: selectedId),
      ),
    ),
  ),
);

class _DoctorPicker extends StatelessWidget {
  const _DoctorPicker({required this.selectedId});

  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DoctorPickerBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select doctor',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              DoctorSearchField(
                onSearched: (search) =>
                    bloc.add(DoctorPickerRequested(search: search)),
              ),
            ],
          ),
        ),
        Expanded(child: _doctors(context)),
      ],
    );
  }

  Widget _doctors(BuildContext context) {
    final bloc = context.read<DoctorPickerBloc>();
    final state = context.watch<DoctorPickerBloc>().state;
    final doctors = state.doctors;
    if (state.status == DoctorPickerStatus.loading) {
      return const Align(alignment: Alignment.topCenter, child: ListLoading());
    }
    if (state.status == DoctorPickerStatus.failed) {
      return SingleChildScrollView(
        child: ListFailed(
          message: state.message ?? '',
          onRetry: () => bloc.add(DoctorPickerRequested(search: state.search)),
        ),
      );
    }
    if (doctors.isEmpty) {
      return SingleChildScrollView(
        child: ListMessage(
          state.search.isEmpty
              ? 'There are no doctors in your area yet'
              : 'No doctors match "${state.search}"',
        ),
      );
    }

    void loadNextPage() => bloc.add(const DoctorPickerNextPageRequested());
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(
        bottom: AppSpacing.sm + MediaQuery.viewPaddingOf(context).bottom,
      ),
      itemCount: doctors.length + (state.hasNext ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == doctors.length) {
          return state.nextPageFailed
              ? ListFailed(
                  message: "Couldn't load more doctors",
                  onRetry: loadNextPage,
                )
              : NextPageLoader(
                  key: ValueKey(state.page),
                  onVisible: loadNextPage,
                );
        }
        final doctor = doctors[index];
        final isSelected = doctor.id == selectedId;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          selected: isSelected,
          selectedColor: Theme.of(context).colorScheme.onSurface,
          title: Text(doctor.fullName),
          // Tells apart doctors with the same name
          subtitle: Text(
            'Master ID ${doctor.masterId} · Chamber ID ${doctor.childId}',
          ),
          trailing: isSelected ? const Icon(Icons.check_rounded) : null,
          onTap: () => Navigator.pop(context, doctor),
        );
      },
    );
  }
}
