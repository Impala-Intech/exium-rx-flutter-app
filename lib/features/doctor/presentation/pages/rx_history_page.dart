import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_brief.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_history_filters.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_review_bar.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The prescriptions of one doctor, newest first. An rm approves or rejects
/// the pending ones, one by one or a selection of them.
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
    final bloc = context.read<RxHistoryBloc>();
    final doctor = state.filter.doctor;
    // The API lets an rm review the entries of their region
    final canReview = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user.isRm,
        _ => false,
      },
    );
    final selectable = state.selectable
        .where((rx) => !state.reviewing.contains(rx.id))
        .toList();
    final selectedCount = state.selected.length;
    final selected = [
      for (final rx in state.entries)
        if (state.selected.contains(rx.id)) rx,
    ];

    return BlocListener<RxHistoryBloc, RxHistoryState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: (context, state) {
        final notice = state.notice!;
        final colors = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(notice.message),
              backgroundColor: notice.failed ? colors.error : null,
            ),
          );
      },
      child: TablePage(
        onRefresh: () => _refresh(context),
        heading: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeading(
              title: doctorName ?? doctor?.fullName ?? 'Rx History',
              subtitle: 'Rx entries of this doctor',
            ),
            if (doctor != null) ...[
              const SizedBox(height: AppSpacing.md),
              DoctorBrief(doctor: doctor),
            ],
            const SizedBox(height: AppSpacing.md),
            const RxHistoryFilters(),
          ],
        ),
        header: RxTableHeader(
          selectAll: canReview
              ? (
                  value: selectedCount == 0
                      ? false
                      : selectedCount >= selectable.length
                      ? true
                      : null,
                  onChanged: selectable.isEmpty
                      ? null
                      : () => bloc.add(const RxHistoryAllSelectionToggled()),
                )
              : null,
        ),
        rows: _rows(context, state, canReview: canReview),
        bottomBar: canReview && selected.isNotEmpty
            ? RxReviewBar(
                count: selected.length,
                quantity: selected.totalQuantity,
                busy: state.selected.any(state.reviewing.contains),
                onReviewed: (status) => bloc.add(
                  RxHistoryReviewed([for (final rx in selected) rx.id], status),
                ),
                onCleared: () => bloc.add(const RxHistorySelectionCleared()),
              )
            : null,
      ),
    );
  }

  Widget _rows(
    BuildContext context,
    RxHistoryState state, {
    required bool canReview,
  }) {
    final bloc = context.read<RxHistoryBloc>();
    final entries = state.entries;
    if (state.status == RxHistoryStatus.failed) {
      return SliverTableStatus(
        child: ListFailed(
          message: state.message ?? '',
          onRetry: () => bloc.add(const RxHistoryRequested()),
        ),
      );
    }
    if (entries.isEmpty) {
      return SliverTableStatus(
        child: state.status == RxHistoryStatus.loading
            ? const ListLoading()
            : ListMessage(
                state.filter.from == null
                    ? 'There are no Rx entries for this doctor yet'
                    : 'No Rx entries match the filters',
              ),
      );
    }

    RxRowReview? reviewOf(RxEntity rx) =>
        canReview && rx.status == RxStatus.pending
        ? RxRowReview(
            selected: state.selected.contains(rx.id),
            busy: state.reviewing.contains(rx.id),
            onSelected: () => bloc.add(RxHistorySelectionToggled(rx.id)),
            onApproved: () =>
                bloc.add(RxHistoryReviewed([rx.id], RxStatus.approved)),
            onRejected: () =>
                bloc.add(RxHistoryReviewed([rx.id], RxStatus.disapproved)),
          )
        : null;

    final hasFooter = state.hasNext && state.status == RxHistoryStatus.loaded;
    void loadNextPage() => bloc.add(const RxHistoryNextPageRequested());
    return SliverList.builder(
      itemCount: entries.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < entries.length) {
          final rx = entries[index];
          return RxTableRow(number: index + 1, rx: rx, review: reviewOf(rx));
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
