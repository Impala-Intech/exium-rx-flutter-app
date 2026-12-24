import 'dart:async';

import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/core/utils/csv_report.dart';
import 'package:exium_rx_app/core/widgets/download_report_button.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/core/widgets/main_app_bar.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/profile/presentation/widgets/user_info_card.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_brief.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_picker.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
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
  const RmHomePage({
    super.key,
    required this.createColleaguesBloc,
    this.scope = const ColleagueScope.all(),
    this.intro,
    this.loadAllDoctors,
  });

  final ColleaguesBloc Function() createColleaguesBloc;

  /// Which colleagues can be chosen.
  final ColleagueScope scope;

  /// Above the colleague, such as who the user is and the rm they chose.
  /// Null shows who the user is.
  final Widget? intro;

  /// Every doctor of the report, for a download. Null when it can't be
  /// downloaded.
  final Future<Either<Failure, List<ColleagueDoctor>>> Function(
    RegionRxFilter filter,
  )?
  loadAllDoctors;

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
      scope: scope,
    );
    if (choice == null || bloc.isClosed) return;
    final filter = bloc.state.filter.withColleague(choice);
    if (filter != bloc.state.filter ||
        bloc.state.status != ColleagueDoctorsStatus.loaded) {
      bloc.add(ColleagueDoctorsRequested(filter: filter));
    }
  }

  Future<CsvReport> _report(RegionRxFilter filter) async {
    final result = await loadAllDoctors!(filter);
    final doctors = result.fold(
      (failure) => throw CsvReportException(failure.message),
      (doctors) => doctors,
    );
    final colleague = filter.colleague;
    final rm = colleague?.colleague?.rm ?? scope.rm;
    final from = filter.from;
    final to = filter.to;
    final today = DateTime.now();
    return CsvReport(
      fileName:
          'colleague-report-'
          '${fileSlug(colleague?.userId ?? 'all')}-${fileDate(today)}.csv',
      rows: [
        ['Colleague Report'],
        [
          'Colleague',
          switch (colleague?.colleague) {
            final one? => '${one.fullName} (${one.userId})',
            null => 'All colleagues',
          },
        ],
        if (rm != null) ['RM', '${rm.fullName} (${rm.userId})'],
        [
          'Dates',
          from != null && to != null
              ? '${fileDate(from)} to ${fileDate(to)}'
              : 'All dates',
        ],
        ['Status', filter.status?.label ?? 'All statuses'],
        if (filter.search.isNotEmpty) ['Search', filter.search],
        ['Downloaded', fileDate(today)],
        [],
        ['#', 'Doctor', 'Master ID', 'Area', 'Total Rx (Qty.)', 'Entries'],
        for (final (index, doctor) in doctors.indexed)
          [
            index + 1,
            doctor.doctorName,
            doctor.masterId,
            doctor.areaName,
            doctor.quantity,
            doctor.entries,
          ],
        [],
        [
          '',
          'Total',
          '',
          '',
          doctors.fold<int>(0, (sum, doctor) => sum + doctor.quantity),
          doctors.fold<int>(0, (sum, doctor) => sum + doctor.entries),
        ],
      ],
    );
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
                      intro ?? const UserInfoCard(),
                      const SizedBox(height: AppSpacing.sm),
                      if (scope.canPick)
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
                          Row(
                            children: [
                              Expanded(
                                child: ColleagueDoctorsCount(state.totalCount),
                              ),
                              if (loadAllDoctors != null &&
                                  state.totalCount > 0)
                                DownloadReportButton(
                                  prepare: () => _report(state.filter),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                  header: const ColleagueDoctorsHeader(),
                  rows: colleague == null
                      ? SliverTableStatus(
                          child: ListMessage(
                            scope.canPick
                                ? 'Select a colleague to see their report'
                                : 'Select an RM, then a colleague',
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
