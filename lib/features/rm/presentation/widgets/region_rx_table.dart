import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/region_rx_bloc.dart';
import 'package:material_ui/material_ui.dart';

const _quantityWidth = 112.0;

class RegionRxHeader extends StatelessWidget {
  const RegionRxHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    return TableCells(
      number: Text('#', style: style),
      main: Text('Doctor', style: style),
      others: [(width: _quantityWidth, child: Text('Rx', style: style))],
    );
  }
}

/// A prescription with its doctor, date, brand and who added it.
class RegionRxRow extends StatelessWidget {
  const RegionRxRow({
    super.key,
    required this.number,
    required this.rx,
    required this.onOpen,
  });

  final int number;
  final RxEntity rx;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final bold = text.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    final muted = text.bodySmall?.copyWith(color: colors.onSurfaceVariant);
    final date = MaterialLocalizations.of(context).formatShortDate(rx.date);
    final details = [date, ?rx.brandName].join(' · ');
    final addedBy = rx.addedBy;

    final row = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: TableCells(
        number: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$number', style: text.bodyMedium),
        ),
        main: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rx.doctorName, style: bold),
                  const SizedBox(height: AppSpacing.xs),
                  Text(details, style: muted),
                  if (addedBy != null) Text('By $addedBy', style: muted),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
        others: [
          (
            width: _quantityWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${rx.quantity} Qty.',
                  textAlign: TextAlign.center,
                  style: bold,
                ),
                const SizedBox(height: AppSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: RxStatusBadge(rx.status),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      // Its own material, because the card would cover the ink
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: onOpen, child: row),
      ),
    );
  }
}

/// A sliver with the rows of a [RegionRxBloc]'s entries, or why there are
/// none. Loads the next page when the end is scrolled into view.
class RegionRxRows extends StatelessWidget {
  const RegionRxRows({
    super.key,
    required this.state,
    required this.emptyMessage,
    required this.onRetry,
    required this.onNextPage,
    required this.onOpen,
  });

  final RegionRxState state;

  /// Shown when there are no entries.
  final String emptyMessage;
  final VoidCallback onRetry;
  final VoidCallback onNextPage;
  final ValueChanged<RxEntity> onOpen;

  @override
  Widget build(BuildContext context) {
    final entries = state.entries;
    if (state.status == RegionRxStatus.failed) {
      return SliverTableStatus(
        child: ListFailed(message: state.message ?? '', onRetry: onRetry),
      );
    }
    if (entries.isEmpty) {
      return SliverTableStatus(
        child: state.status == RegionRxStatus.loading
            ? const ListLoading()
            : ListMessage(emptyMessage),
      );
    }

    final hasFooter = state.hasNext && state.status == RegionRxStatus.loaded;
    return SliverList.builder(
      itemCount: entries.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < entries.length) {
          final rx = entries[index];
          return RegionRxRow(
            number: index + 1,
            rx: rx,
            onOpen: () => onOpen(rx),
          );
        }
        return state.nextPageFailed
            ? ListFailed(
                message: "Couldn't load more entries",
                onRetry: onNextPage,
              )
            : NextPageLoader(key: ValueKey(state.page), onVisible: onNextPage);
      },
    );
  }
}

/// How many entries match the filter, on all pages.
class RegionRxCount extends StatelessWidget {
  const RegionRxCount(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      count == 1 ? '1 entry' : '$count entries',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
