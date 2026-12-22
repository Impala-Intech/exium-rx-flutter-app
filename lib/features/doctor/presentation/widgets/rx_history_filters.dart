import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Needs a [RxHistoryBloc] above it.
class RxHistoryFilters extends StatelessWidget {
  const RxHistoryFilters({super.key});

  void _apply(BuildContext context, RxHistoryFilter filter) {
    final bloc = context.read<RxHistoryBloc>();
    if (filter != bloc.state.filter) {
      bloc.add(RxHistoryRequested(filter: filter));
    }
  }

  Future<void> _pickDates(BuildContext context) async {
    final filter = context.read<RxHistoryBloc>().state.filter;
    final dates = await pickRxDates(context, from: filter.from, to: filter.to);
    if (dates == null || !context.mounted) return;
    _apply(context, filter.withDates(dates.start, dates.end));
  }

  @override
  Widget build(BuildContext context) {
    final filter = context.select((RxHistoryBloc bloc) => bloc.state.filter);

    return Align(
      alignment: Alignment.centerLeft,
      child: FilterButton(
        icon: Icons.calendar_today_outlined,
        placeholder: 'All dates',
        value: rxDatesLabel(context, filter.from, filter.to),
        clearTooltip: 'Show all dates',
        onPressed: () => _pickDates(context),
        onCleared: () => _apply(context, filter.withDates(null, null)),
      ),
    );
  }
}
