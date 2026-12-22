import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_brief.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_history_filters.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The prescriptions of one doctor, newest first.
/// Needs a [RxHistoryBloc] above it.
class RxHistoryPage extends StatelessWidget {
  const RxHistoryPage({super.key, required this.doctorName});

  /// Null when the page is opened by an address without it.
  final String? doctorName;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<RxHistoryBloc>()..add(const RxHistoryRequested());
    await bloc.stream.firstWhere(
      (state) => state.status != RxHistoryStatus.loading,
      orElse: () => bloc.state,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RxHistoryBloc>().state;
    final doctor = state.filter.doctor;

    return TablePage(
      onRefresh: () => _refresh(context),
      heading: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeading(
            title: doctorName ?? 'Rx History',
            subtitle: 'Rx entries of this doctor',
          ),
          const SizedBox(height: AppSpacing.md),
          const RxHistoryFilters(),
          if (doctor != null) ...[
            const SizedBox(height: AppSpacing.sm),
            DoctorBrief(doctor: doctor),
          ],
        ],
      ),
      header: const RxTableHeader(),
      rows: _rows(context, state),
    );
  }

  Widget _rows(BuildContext context, RxHistoryState state) {
    final bloc = context.read<RxHistoryBloc>();
    final entries = state.entries;
    if (state.status == RxHistoryStatus.failed) {
      return SliverToBoxAdapter(
        child: ListFailed(
          message: state.message ?? '',
          onRetry: () => bloc.add(const RxHistoryRequested()),
        ),
      );
    }
    if (entries.isEmpty) {
      return SliverToBoxAdapter(
        child: state.status == RxHistoryStatus.loading
            ? const ListLoading()
            : ListMessage(
                state.filter.from == null
                    ? 'There are no Rx entries for this doctor yet'
                    : 'No Rx entries match the filters',
              ),
      );
    }

    final hasFooter = state.hasNext && state.status == RxHistoryStatus.loaded;
    void loadNextPage() => bloc.add(const RxHistoryNextPageRequested());
    return SliverList.builder(
      itemCount: entries.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < entries.length) {
          return RxTableRow(number: index + 1, rx: entries[index]);
        }
        return state.nextPageFailed
            ? ListFailed(
                message: "Couldn't load more entries",
                onRetry: loadNextPage,
              )
            : NextPageLoader(
                key: ValueKey(state.page),
                onVisible: loadNextPage,
              );
      },
    );
  }
}
