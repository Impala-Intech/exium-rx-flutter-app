import 'dart:async';

import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/core/utils/csv_report.dart';
import 'package:exium_rx_app/core/widgets/download_report_button.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/core/widgets/main_app_bar.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_review_bar.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_summary.dart';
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
/// nothing until a colleague is chosen. For one colleague, also who they are
/// and their counts of today. Starts with the entries of today. An rm approves
/// the pending entries of the last 7 days, by doctor, a selection of them or
/// all at once.
/// Needs a [ColleagueDoctorsBloc] above it.
class RmHomePage extends StatelessWidget {
  const RmHomePage({
    super.key,
    required this.createColleaguesBloc,
    this.scope = const ColleagueScope.all(),
    this.intro,
    this.loadAllDoctors,
    this.loadDoctorsToApprove,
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

  /// Every doctor of the report, to approve all of their pending entries.
  /// Null when they can't be approved all at once.
  final Future<Either<Failure, List<ColleagueDoctor>>> Function(
    RegionRxFilter filter,
  )?
  loadDoctorsToApprove;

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
    var filter = bloc.state.filter.withColleague(choice);
    // The dates can only be changed once a colleague is chosen
    if (bloc.state.filter.colleague == null) {
      final today = RxDay.today.date;
      filter = filter.withDates(today, today);
    }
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

  Future<void> _openDoctor(
    BuildContext context,
    ColleagueDoctor doctor, {
    required bool canReview,
  }) async {
    final bloc = context.read<ColleagueDoctorsBloc>();
    await context.push(
      AppRoutes.doctorRxHistoryOf(doctor.doctorId, doctor.doctorName),
    );
    // Entries may have been reviewed there
    if (canReview && !bloc.isClosed) {
      bloc.add(const ColleagueDoctorsRequested());
    }
  }

  /// Asks first when it is more than one entry.
  Future<void> _approve(BuildContext context, ColleagueDoctor doctor) async {
    final bloc = context.read<ColleagueDoctorsBloc>();
    if (doctor.pending.length > 1) {
      final confirmed = await showRxReviewDialog(
        context,
        count: doctor.pending.length,
        quantity: _quantityOf([doctor]),
        status: RxStatus.approved,
      );
      if (confirmed != true || bloc.isClosed) return;
    }
    bloc.add(ColleagueDoctorsApproved({doctor.doctorId}));
  }

  /// Approves the pending entries that match the filter, also of the doctors
  /// on the pages that aren't loaded yet. Asks first.
  Future<void> _approveAll(BuildContext context) async {
    final bloc = context.read<ColleagueDoctorsBloc>();
    final filter = bloc.state.filter;
    final result = await loadDoctorsToApprove!(filter);
    // The entries are for another filter when it was changed meanwhile
    if (!context.mounted || bloc.isClosed || bloc.state.filter != filter) {
      return;
    }
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure != null) {
      _showMessage(context, failure.message, failed: true);
      return;
    }
    final doctors = result
        .getOrElse(() => const [])
        .where(bloc.state.canApprove)
        .toList();
    if (doctors.isEmpty) {
      _showMessage(context, 'There are no pending entries to approve');
      return;
    }
    final confirmed = await showRxReviewDialog(
      context,
      count: doctors.fold(0, (sum, doctor) => sum + doctor.pending.length),
      quantity: _quantityOf(doctors),
      status: RxStatus.approved,
    );
    if (confirmed != true || bloc.isClosed) return;
    bloc.add(ColleagueDoctorsAllApproved(doctors));
  }

  static int _quantityOf(List<ColleagueDoctor> doctors) => doctors
      .expand((doctor) => doctor.pending)
      .fold(0, (sum, rx) => sum + rx.quantity);

  void _showNotice(BuildContext context, ColleagueDoctorsState state) {
    final notice = state.notice!;
    _showMessage(context, notice.message, failed: notice.failed);
  }

  void _showMessage(
    BuildContext context,
    String message, {
    bool failed = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: failed ? colors.error : null,
        ),
      );
  }

  Widget _approveBar(
    ColleagueDoctorsBloc bloc,
    List<ColleagueDoctor> selected,
  ) {
    final ids = {for (final doctor in selected) doctor.doctorId};
    return RxReviewBar(
      count: selected.fold(0, (sum, doctor) => sum + doctor.pending.length),
      quantity: _quantityOf(selected),
      label: ids.length == 1
          ? '1 doctor selected'
          : '${ids.length} doctors selected',
      canReject: false,
      busy: ids.any(bloc.state.approving.contains),
      onReviewed: (_) => bloc.add(ColleagueDoctorsApproved(ids)),
      onCleared: () => bloc.add(const ColleagueDoctorsSelectionCleared()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<ColleagueDoctorsBloc>();
    final state = bloc.state;
    final colleague = state.filter.colleague;
    // The API lets an rm review the entries of their region
    final canReview = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user.isRm,
        _ => false,
      },
    );
    final canApprove =
        canReview && colleague != null && state.filter.isWithinLastWeek;
    final selectable = state.selectable.length;
    // Doctors on the next pages may have pending entries too
    final canApproveAll =
        canApprove &&
        loadDoctorsToApprove != null &&
        (state.filter.status ?? RxStatus.pending) == RxStatus.pending &&
        (state.hasNext ||
            state.doctors.any((doctor) => doctor.pending.isNotEmpty));
    final selected = [
      if (canApprove)
        for (final doctor in state.doctors)
          if (state.selected.contains(doctor.doctorId)) doctor,
    ];

    final page = GradientScaffold(
      appBar: const MainAppBar(),
      bottomBar: selected.isEmpty ? null : _approveBar(bloc, selected),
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
                        const SizedBox(height: AppSpacing.md),
                        // The same as on the mio's own home page
                        RxSummary(
                          day: RxDay.today,
                          quantity: state.today?.quantity,
                          doctors: state.today?.doctors,
                        ),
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
                        if (canReview) ...[
                          const SizedBox(height: AppSpacing.sm),
                          RxStatusChips(
                            selected: state.filter.status,
                            counts: state.statusCounts,
                            onChanged: (status) => bloc.add(
                              ColleagueDoctorsRequested(
                                filter: bloc.state.filter.withStatus(status),
                              ),
                            ),
                          ),
                        ],
                        if (state.status == ColleagueDoctorsStatus.loaded) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: ColleagueDoctorsCount(state.totalCount),
                              ),
                              if (canApproveAll)
                                ApproveAllButton(
                                  busy: state.approving.isNotEmpty,
                                  onPressed: () => _approveAll(context),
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
                  header: ColleagueDoctorsHeader(
                    selectAll: canApprove
                        ? (
                            value: selected.isEmpty
                                ? false
                                : selected.length >= selectable
                                ? true
                                : null,
                            onChanged: selectable == 0
                                ? null
                                : () => bloc.add(
                                    const ColleagueDoctorsAllSelectionToggled(),
                                  ),
                          )
                        : null,
                  ),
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
                          onOpen: (doctor) => unawaited(
                            _openDoctor(context, doctor, canReview: canReview),
                          ),
                          greenQuantity: canReview,
                          approvalOf: (doctor) =>
                              canApprove && doctor.pending.isNotEmpty
                              ? DoctorApproval(
                                  selected: state.selected.contains(
                                    doctor.doctorId,
                                  ),
                                  busy: state.approving.contains(
                                    doctor.doctorId,
                                  ),
                                  onSelected: () => bloc.add(
                                    ColleagueDoctorsSelectionToggled(
                                      doctor.doctorId,
                                    ),
                                  ),
                                  onApproved: () =>
                                      unawaited(_approve(context, doctor)),
                                )
                              : null,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return BlocListener<ColleagueDoctorsBloc, ColleagueDoctorsState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: _showNotice,
      child: page,
    );
  }
}
