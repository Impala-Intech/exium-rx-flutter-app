import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_brief.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_picker.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/monthly_rx_rows.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_count_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The doctor history tab: the Rx count of a doctor in each month of this year.
/// Needs a [DoctorMonthlyRxBloc] above it.
class DoctorHistoryPage extends StatelessWidget {
  const DoctorHistoryPage({super.key, required this.createDoctorPickerBloc});

  final DoctorPickerBloc Function() createDoctorPickerBloc;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<DoctorMonthlyRxBloc>();
    if (bloc.state.doctor == null) return;
    bloc.add(const MonthlyRxRequested());
    await bloc.stream.firstWhere(
      (state) => state.status != MonthlyRxStatus.loading,
      orElse: () => bloc.state,
    );
  }

  Future<void> _pickDoctor(BuildContext context) async {
    final bloc = context.read<DoctorMonthlyRxBloc>();
    final doctor = await showDoctorPicker(
      context,
      createBloc: createDoctorPickerBloc,
      selectedId: bloc.state.doctor?.id,
    );
    if (doctor == null || bloc.isClosed) return;
    bloc.add(MonthlyRxRequested(doctor: doctor));
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<DoctorMonthlyRxBloc>();
    final doctor = bloc.state.doctor;

    return TablePage(
      onRefresh: () => _refresh(context),
      heading: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            title: 'Doctor History',
            subtitle: 'Total Rx of a doctor in each month this year',
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterButton(
              icon: Icons.person_search_outlined,
              placeholder: 'Select doctor',
              value: doctor?.fullName,
              onPressed: () => _pickDoctor(context),
            ),
          ),
          if (doctor != null) ...[
            const SizedBox(height: AppSpacing.sm),
            DoctorBrief(doctor: doctor),
          ],
        ],
      ),
      header: const RxCountHeader(label: 'Month'),
      rows: doctor == null
          ? const SliverToBoxAdapter(
              child: ListMessage('Select a doctor to see the Rx of each month'),
            )
          : MonthlyRxRows(
              state: bloc.state,
              onRetry: () => bloc.add(const MonthlyRxRequested()),
            ),
    );
  }
}
