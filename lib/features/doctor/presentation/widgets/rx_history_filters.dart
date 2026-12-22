import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Needs a [RxHistoryBloc] above it.
class RxHistoryFilters extends StatelessWidget {
  const RxHistoryFilters({super.key});

  static final _firstDate = DateTime(2020);

  void _apply(BuildContext context, RxHistoryFilter filter) {
    final bloc = context.read<RxHistoryBloc>();
    if (filter != bloc.state.filter) {
      bloc.add(RxHistoryRequested(filter: filter));
    }
  }

  Future<void> _pickDates(BuildContext context) async {
    final filter = context.read<RxHistoryBloc>().state.filter;
    final (from, to) = (filter.from, filter.to);
    final dates = await showDateRangePicker(
      context: context,
      firstDate: _firstDate,
      lastDate: DateTime.now(),
      initialDateRange: from != null && to != null
          ? DateTimeRange(start: from, end: to)
          : null,
      helpText: 'Select dates',
      saveText: 'Apply',
    );
    if (dates == null || !context.mounted) return;
    _apply(context, filter.withDates(dates.start, dates.end));
  }

  static String? _datesLabel(BuildContext context, RxHistoryFilter filter) {
    final (from, to) = (filter.from, filter.to);
    if (from == null || to == null) return null;
    final format = MaterialLocalizations.of(context).formatShortDate;
    return from == to ? format(from) : '${format(from)} – ${format(to)}';
  }

  @override
  Widget build(BuildContext context) {
    final filter = context.select((RxHistoryBloc bloc) => bloc.state.filter);

    return Align(
      alignment: Alignment.centerLeft,
      child: FilterButton(
        icon: Icons.calendar_today_outlined,
        placeholder: 'All dates',
        value: _datesLabel(context, filter),
        clearTooltip: 'Show all dates',
        onPressed: () => _pickDates(context),
        onCleared: () => _apply(context, filter.withDates(null, null)),
      ),
    );
  }
}
