import 'dart:async';

import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/core/widgets/main_app_bar.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_brief.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_picker.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/colleague_doctors_bloc.dart';
import 'package:exium_rx_app/features/rm/presentation/widgets/colleague_doctors_table.dart';
import 'package:exium_rx_app/features/rm/presentation/widgets/region_rx_filters.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The rm's home tab: every doctor of one colleague, or of all of them, with
/// their total Rx, highest first. Includes the doctors without any. Shows
/// nothing until a colleague is chosen.
/// Needs a [ColleagueDoctorsBloc] above it.
class RmHomePage extends StatelessWidget {
  const RmHomePage({super.key, required this.createColleaguesBloc});

  final ColleaguesBloc Function() createColleaguesBloc;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ColleagueDoctorsBloc>();
    if (bloc.state.filter.colleague == null) return;
    bloc.add(const ColleagueDoctorsRequested());
    await bloc.stream.firstWhere(
      (state) => state.status != ColleagueDoctorsStatus.loading,
      orElse: () => bloc.state,
    );
  }

  Future<void> _pickColleague(BuildContext context) async {
    final bloc = context.read<ColleagueDoctorsBloc>();
    final choice = await showColleaguePicker(
      context,
      createBloc: createColleaguesBloc,
      selected: bloc.state.filter.colleague,
    );
    if (choice == null || bloc.isClosed) return;
    final filter = bloc.state.filter.withColleague(choice);
    if (filter != bloc.state.filter ||
        bloc.state.status != ColleagueDoctorsStatus.loaded) {
      bloc.add(ColleagueDoctorsRequested(filter: filter));
    }
  }

  void _openDoctor(BuildContext context, ColleagueDoctor doctor) => unawaited(
    context.push(
      AppRoutes.doctorRxHistoryOf(doctor.doctorId, doctor.doctorName),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<ColleagueDoctorsBloc>();
    final state = bloc.state;
    final colleague = state.filter.colleague;

    return GradientScaffold(
      appBar: const MainAppBar(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverTableCard(
                  heading: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PageHeading(
                        title: 'Colleague Report',
                        subtitle:
                            'Total Rx of each doctor of a colleague, '
                            'or of all of them',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilterButton(
                          icon: Icons.person_search_outlined,
                          placeholder: 'Select colleague',
                          value: colleague?.label,
                          onPressed: () => _pickColleague(context),
                        ),
                      ),
                      if (colleague?.colleague case final one?) ...[
                        const SizedBox(height: AppSpacing.sm),
                        ColleagueBrief(colleague: one),
                      ],
                      if (colleague != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        RegionRxFilters(
                          filter: state.filter,
                          readFilter: () => bloc.state.filter,
                          searchHint: 'Search by doctor, master ID',
                          onChanged: (filter) => bloc.add(
                            ColleagueDoctorsRequested(filter: filter),
                          ),
                        ),
                        if (state.status == ColleagueDoctorsStatus.loaded) ...[
                          const SizedBox(height: AppSpacing.sm),
                          ColleagueDoctorsCount(state.totalCount),
                        ],
                      ],
                    ],
                  ),
                  header: const ColleagueDoctorsHeader(),
                  rows: colleague == null
                      ? const SliverTableStatus(
                          child: ListMessage(
                            'Select a colleague to see their report',
                          ),
                        )
                      : ColleagueDoctorsRows(
                          state: state,
                          emptyMessage: state.filter.search.isEmpty
                              ? 'There are no doctors yet'
                              : 'No doctors match "${state.filter.search}"',
                          onRetry: () =>
                              bloc.add(const ColleagueDoctorsRequested()),
                          onNextPage: () => bloc.add(
                            const ColleagueDoctorsNextPageRequested(),
                          ),
                          onOpen: (doctor) => _openDoctor(context, doctor),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
