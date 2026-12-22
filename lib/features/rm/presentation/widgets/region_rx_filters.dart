import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_search_field.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:material_ui/material_ui.dart';

/// The search, dates and status of a region report.
class RegionRxFilters extends StatelessWidget {
  const RegionRxFilters({
    super.key,
    required this.filter,
    required this.readFilter,
    required this.onChanged,
    this.searchHint = 'Search by doctor, master ID, user ID',
  });

  /// The filter shown.
  final RegionRxFilter filter;

  /// The latest filter, which may have changed while a dialog was open.
  final RegionRxFilter Function() readFilter;

  /// Called only with a filter that differs from the latest one.
  final ValueChanged<RegionRxFilter> onChanged;
  final String searchHint;

  void _apply(BuildContext context, RegionRxFilter filter) {
    if (filter != readFilter()) onChanged(filter);
  }

  RegionRxFilter _filterOf(BuildContext context) => readFilter();

  Future<void> _pickDates(BuildContext context) async {
    final filter = _filterOf(context);
    final dates = await pickRxDates(context, from: filter.from, to: filter.to);
    if (dates == null || !context.mounted) return;
    _apply(context, _filterOf(context).withDates(dates.start, dates.end));
  }

  Future<void> _pickStatus(BuildContext context) async {
    final selected = _filterOf(context).status;
    final status = await showDialog<RxStatus>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select status'),
        children: [
          for (final status in RxStatus.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, status),
              child: Row(
                children: [
                  Expanded(child: Text(status.label)),
                  if (status == selected) const Icon(Icons.check_rounded),
                ],
              ),
            ),
        ],
      ),
    );
    if (status == null || !context.mounted) return;
    _apply(context, _filterOf(context).withStatus(status));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DoctorSearchField(
          hintText: searchHint,
          onSearched: (search) =>
              _apply(context, _filterOf(context).withSearch(search)),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilterButton(
              icon: Icons.calendar_today_outlined,
              placeholder: 'All dates',
              value: rxDatesLabel(context, filter.from, filter.to),
              clearTooltip: 'Show all dates',
              onPressed: () => _pickDates(context),
              onCleared: () => _apply(context, filter.withDates(null, null)),
            ),
            FilterButton(
              icon: Icons.filter_list_rounded,
              placeholder: 'All statuses',
              value: filter.status?.label,
              clearTooltip: 'Show all statuses',
              onPressed: () => _pickStatus(context),
              onCleared: () => _apply(context, filter.withStatus(null)),
            ),
          ],
        ),
      ],
    );
  }
}
