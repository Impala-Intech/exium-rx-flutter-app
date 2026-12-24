import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/utils/csv_report.dart';
import 'package:exium_rx_app/core/widgets/download_report_button.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/month_report_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_brief.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_picker.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/month_picker.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/month_report_table.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The Rx count of each doctor in a month, which can be compared with another
/// month. For an mio, of their own month. For a manager, of a colleague they
/// choose, in a month they choose.
/// Needs a [MonthReportBloc] above it.
class MonthReportPage extends StatelessWidget {
  /// An mio's month: the month is fixed, and the title.
  const MonthReportPage.month({super.key})
    : createColleaguesBloc = null,
      scope = const ColleagueScope.all(),
      intro = null,
      canDownload = false,
      canPickMonth = false,
      title = null,
      subtitle = 'Total Rx of each doctor in this month';

  /// An mio's own report, in any month.
  const MonthReportPage.own({super.key})
    : createColleaguesBloc = null,
      scope = const ColleagueScope.all(),
      intro = null,
      canDownload = false,
      canPickMonth = true,
      title = 'Monthly Report',
      subtitle = 'Total Rx of each doctor in a month';

  /// A manager's report of their colleagues, in any month.
  const MonthReportPage.colleagues({
    super.key,
    required ColleaguesBloc Function() this.createColleaguesBloc,
    this.scope = const ColleagueScope.all(),
    this.intro,
    this.canDownload = false,
  }) : canPickMonth = true,
       title = 'Monthly Report',
       subtitle = 'Total Rx of each doctor in a month, by colleague';

  /// Null when there is no colleague to choose.
  final ColleaguesBloc Function()? createColleaguesBloc;

  /// Which colleagues can be chosen.
  final ColleagueScope scope;

  /// Above the colleague, such as who the user is and the rm they chose.
  final Widget? intro;

  /// Whether the report can be saved as a file.
  final bool canDownload;

  /// Whether the month can change.
  final bool canPickMonth;

  /// Null for the name of the month.
  final String? title;
  final String subtitle;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<MonthReportBloc>();
    if (bloc.state.status == MonthReportStatus.idle) return;
    bloc.add(const MonthReportRequested());
    await bloc.stream.firstWhere(
      (state) => state.status != MonthReportStatus.loading,
      orElse: () => bloc.state,
    );
  }

  void _apply(BuildContext context, MonthReportFilter filter) {
    final bloc = context.read<MonthReportBloc>();
    if (filter != bloc.state.filter) {
      bloc.add(MonthReportRequested(filter: filter));
    }
  }

  MonthReportFilter _filterOf(BuildContext context) =>
      context.read<MonthReportBloc>().state.filter;

  Future<void> _pickColleague(BuildContext context) async {
    final choice = await showColleaguePicker(
      context,
      createBloc: createColleaguesBloc!,
      selected: _filterOf(context).colleague,
      scope: scope,
    );
    if (choice == null || !context.mounted) return;
    _apply(context, _filterOf(context).withColleague(choice));
  }

  Future<void> _pickMonth(BuildContext context) async {
    final month = await showMonthPicker(
      context,
      initial: _filterOf(context).month,
    );
    if (month == null || !context.mounted) return;
    _apply(context, _filterOf(context).withMonth(month));
  }

  Future<void> _pickCompareMonth(BuildContext context) async {
    final filter = _filterOf(context);
    final month = await showMonthPicker(
      context,
      initial: filter.compareMonth ?? previousMonth(filter.month),
      title: 'Compare with',
    );
    if (month == null || !context.mounted) return;
    _apply(context, _filterOf(context).withCompareMonth(month));
  }

  CsvReport _report(MonthReportFilter filter, MonthReport report) {
    final colleague = filter.colleague;
    final rm = colleague?.colleague?.rm ?? scope.rm;
    final month = shortMonthLabel(report.month);
    final compareMonth = switch (report.compareMonth) {
      final month? => shortMonthLabel(month),
      null => null,
    };
    final compareQuantity = report.compareQuantity;
    return CsvReport(
      fileName:
          'monthly-report-${fileSlug(colleague?.userId ?? 'all')}-'
          '${fileDate(report.month).substring(0, 7)}.csv',
      rows: [
        ['Monthly Report'],
        if (colleague != null)
          [
            'Colleague',
            switch (colleague.colleague) {
              final one? => '${one.fullName} (${one.userId})',
              null => 'All colleagues',
            },
          ],
        if (rm != null) ['RM', '${rm.fullName} (${rm.userId})'],
        ['Month', month],
        if (compareMonth != null) ['Compared with', compareMonth],
        ['Downloaded', fileDate(DateTime.now())],
        [],
        [
          '#',
          'Doctor',
          '$month (Qty.)',
          if (compareMonth != null) ...['$compareMonth (Qty.)', 'Change'],
        ],
        for (final (index, doctor) in report.doctors.indexed)
          [
            index + 1,
            doctor.doctorName,
            doctor.quantity,
            if (compareMonth != null) ...[
              doctor.compareQuantity ?? 0,
              doctor.quantity - (doctor.compareQuantity ?? 0),
            ],
          ],
        [],
        [
          '',
          'Total',
          report.quantity,
          if (compareMonth != null) ...[
            compareQuantity ?? 0,
            report.quantity - (compareQuantity ?? 0),
          ],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MonthReportBloc>().state;
    final filter = state.filter;
    final colleague = filter.colleague;
    final canPickColleague = createColleaguesBloc != null;
    final report = state.report;

    return TablePage(
      onRefresh: () => _refresh(context),
      heading: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeading(
            title:
                title ??
                MaterialLocalizations.of(context).formatMonthYear(filter.month),
            subtitle: subtitle,
          ),
          const SizedBox(height: AppSpacing.md),
          if (intro case final intro?) ...[
            intro,
            const SizedBox(height: AppSpacing.sm),
          ],
          if (canPickColleague && scope.canPick) ...[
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
            const SizedBox(height: AppSpacing.sm),
          ],
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (canPickMonth)
                FilterButton(
                  icon: Icons.calendar_month_outlined,
                  placeholder: 'Select month',
                  value: shortMonthLabel(filter.month),
                  onPressed: () => _pickMonth(context),
                ),
              FilterButton(
                icon: Icons.compare_arrows_rounded,
                placeholder: 'Compare with a month',
                value: switch (filter.compareMonth) {
                  final month? => 'vs ${shortMonthLabel(month)}',
                  null => null,
                },
                clearTooltip: 'Stop comparing',
                onPressed: () => _pickCompareMonth(context),
                onCleared: () => _apply(context, filter.withCompareMonth(null)),
              ),
            ],
          ),
          if (report != null) ...[
            const SizedBox(height: AppSpacing.md),
            MonthReportTotals(report: report),
            if (canDownload &&
                state.status == MonthReportStatus.loaded &&
                report.doctors.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: DownloadReportButton(
                  prepare: () async => _report(filter, report),
                ),
              ),
            ],
          ],
        ],
      ),
      header: MonthReportHeader(
        month: filter.month,
        compareMonth: filter.compareMonth,
      ),
      rows: _rows(context, state),
    );
  }

  Widget _rows(BuildContext context, MonthReportState state) {
    final bloc = context.read<MonthReportBloc>();
    if (state.status == MonthReportStatus.idle) {
      return SliverTableStatus(
        child: ListMessage(
          scope.canPick
              ? 'Select a colleague to see their report'
              : 'Select an RM, then a colleague',
        ),
      );
    }
    if (state.status == MonthReportStatus.failed) {
      return SliverTableStatus(
        child: ListFailed(
          message: state.message ?? '',
          onRetry: () => bloc.add(const MonthReportRequested()),
        ),
      );
    }
    final doctors = state.report?.doctors ?? const [];
    if (doctors.isEmpty) {
      return SliverTableStatus(
        child: state.status == MonthReportStatus.loading
            ? const ListLoading()
            : ListMessage(
                state.filter.compareMonth == null
                    ? 'There are no Rx entries in this month'
                    : 'There are no Rx entries in either month',
              ),
      );
    }

    return SliverList.builder(
      itemCount: doctors.length,
      itemBuilder: (context, index) =>
          MonthReportRow(number: index + 1, doctor: doctors[index]),
    );
  }
}
