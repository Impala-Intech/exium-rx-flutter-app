import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/monthly_rx_rows.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_count_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The history tab: the Rx count of each month of this year.
/// Needs a [MonthlyRxBloc] above it.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<MonthlyRxBloc>()..add(const MonthlyRxRequested());
    await bloc.stream.firstWhere(
      (state) => state.status != MonthlyRxStatus.loading,
      orElse: () => bloc.state,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<MonthlyRxBloc>();

    return TablePage(
      onRefresh: () => _refresh(context),
      heading: const PageHeading(
        title: 'History',
        subtitle: 'Total Rx of each month this year',
      ),
      header: const RxCountHeader(label: 'Month'),
      rows: MonthlyRxRows(
        state: bloc.state,
        onRetry: () => bloc.add(const MonthlyRxRequested()),
        onOpen: (month) => context.push(AppRoutes.monthHistory(month)),
      ),
    );
  }
}
