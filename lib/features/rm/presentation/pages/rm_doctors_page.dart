import 'dart:async';

import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_brief.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_picker.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/region_rx_bloc.dart';
import 'package:exium_rx_app/features/rm/presentation/widgets/region_rx_table.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The rm's doctors tab: the Rx entries of a doctor they choose, in the last 7
/// days. Shows nothing until a doctor is chosen.
/// Needs a [RegionRxBloc] above it.
class RmDoctorsPage extends StatelessWidget {
  const RmDoctorsPage({super.key, required this.createDoctorPickerBloc});

  final DoctorPickerBloc Function() createDoctorPickerBloc;

  /// Today and the 6 days before it.
  static RegionRxFilter lastWeek(RegionRxFilter filter) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return filter.withDates(
      DateTime(today.year, today.month, today.day - 6),
      today,
    );
  }

  // With the dates again, because the day may have changed
  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<RegionRxBloc>();
    if (bloc.state.filter.doctor == null) return;
    bloc.add(RegionRxRequested(filter: lastWeek(bloc.state.filter)));
    await bloc.stream.firstWhere(
      (state) => state.status != RegionRxStatus.loading,
      orElse: () => bloc.state,
    );
  }

  Future<void> _pickDoctor(BuildContext context) async {
    final bloc = context.read<RegionRxBloc>();
    final doctor = await showDoctorPicker(
      context,
      createBloc: createDoctorPickerBloc,
      selectedId: bloc.state.filter.doctor?.id,
    );
    if (doctor == null || bloc.isClosed) return;
    bloc.add(
      RegionRxRequested(filter: lastWeek(bloc.state.filter.withDoctor(doctor))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<RegionRxBloc>();
    final state = bloc.state;
    final filter = state.filter;
    final doctor = filter.doctor;

    return TablePage(
      onRefresh: () => _refresh(context),
      heading: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            title: 'Doctor Rx',
            subtitle: 'Rx entries of a doctor in the last 7 days',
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
            if (rxDatesLabel(context, filter.from, filter.to)
                case final dates?) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                state.status == RegionRxStatus.loaded
                    ? '$dates · ${_entries(state.totalCount)}'
                    : dates,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ],
      ),
      header: const RegionRxHeader(),
      rows: doctor == null
          ? const SliverTableStatus(
              child: ListMessage('Select a doctor to see their last 7 days'),
            )
          : RegionRxRows(
              state: state,
              emptyMessage: 'There are no Rx entries in the last 7 days',
              onRetry: () => bloc.add(const RegionRxRequested()),
              onNextPage: () => bloc.add(const RegionRxNextPageRequested()),
              onOpen: (rx) => unawaited(
                context.push(
                  AppRoutes.doctorRxHistoryOf(rx.doctorId, rx.doctorName),
                ),
              ),
            ),
    );
  }

  static String _entries(int count) =>
      count == 1 ? '1 entry' : '$count entries';
}
