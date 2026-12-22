import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_count_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A sliver with the Rx count of each month.
class MonthlyRxRows extends StatelessWidget {
  const MonthlyRxRows({
    super.key,
    required this.state,
    required this.onRetry,
    this.onOpen,
  });

  final MonthlyRxState state;
  final VoidCallback onRetry;

  /// Called with the 1st of the month. Null when a month can't be opened.
  final ValueChanged<DateTime>? onOpen;

  @override
  Widget build(BuildContext context) {
    if (state.status == MonthlyRxStatus.failed) {
      return SliverTableStatus(
        child: ListFailed(message: state.message ?? '', onRetry: onRetry),
      );
    }
    final months = state.months;
    if (months.isEmpty) return const SliverTableStatus(child: ListLoading());

    final format = MaterialLocalizations.of(context).formatMonthYear;
    final onOpen = this.onOpen;
    return SliverList.builder(
      itemCount: months.length,
      itemBuilder: (context, index) {
        final month = months[index];
        return RxCountRow(
          number: index + 1,
          label: format(month.month),
          quantity: month.quantity,
          onOpen: onOpen == null ? null : () => onOpen(month.month),
        );
      },
    );
  }
}
