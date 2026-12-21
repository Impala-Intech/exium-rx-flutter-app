import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The prescriptions of the user's doctors, newest first. Needs a
/// [RxHistoryBloc] above it.
class RxHistoryPage extends StatelessWidget {
  const RxHistoryPage({super.key});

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

    return GradientScaffold(
      appBar: AppBar(title: const Text('Rx history')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    // Clear of the floating tabs
                    AppSpacing.sm + MediaQuery.paddingOf(context).bottom,
                  ),
                  sliver: _entries(context, state),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _entries(BuildContext context, RxHistoryState state) {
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
            : const ListMessage(
                'There are no Rx entries yet. Add one from the Home tab.',
              ),
      );
    }

    final hasFooter = state.hasNext && state.status == RxHistoryStatus.loaded;
    void loadNextPage() => bloc.add(const RxHistoryNextPageRequested());
    return SliverList.builder(
      itemCount: entries.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < entries.length) return RxTile(rx: entries[index]);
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
