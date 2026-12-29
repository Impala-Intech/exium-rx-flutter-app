import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:material_ui/material_ui.dart';

const _quantityWidth = 112.0;

/// A checkbox that fits the number cell of [TableCells].
class RxRowCheckbox extends StatelessWidget {
  const RxRowCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  /// Null for some of them.
  final bool? value;
  final VoidCallback? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Checkbox(
    value: value,
    tristate: value == null,
    onChanged: onChanged == null ? null : (_) => onChanged!(),
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    semanticLabel: semanticLabel,
  );
}

class RxTableHeader extends StatelessWidget {
  const RxTableHeader({super.key, this.selectAll});

  /// In place of the "#": whether all the pending rows are selected, null
  /// when some of them are, and what selects or unselects them all. Leave it
  /// out when the rows can't be selected.
  final ({bool? value, VoidCallback? onChanged})? selectAll;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600);
    final selectAll = this.selectAll;

    return TableCells(
      number: selectAll == null
          ? Text('#', style: style)
          : RxRowCheckbox(
              value: selectAll.value,
              onChanged: selectAll.onChanged,
              semanticLabel: 'Select all pending entries',
            ),
      main: Text('Date', style: style),
      others: [(width: _quantityWidth, child: Text('Rx', style: style))],
    );
  }
}

/// How a pending row is reviewed.
class RxRowReview {
  const RxRowReview({
    required this.selected,
    required this.busy,
    required this.onSelected,
    required this.onApproved,
    required this.onRejected,
  });

  final bool selected;

  /// While its review is being saved. Its buttons are off then.
  final bool busy;
  final VoidCallback onSelected;
  final VoidCallback onApproved;
  final VoidCallback onRejected;
}

class RxTableRow extends StatelessWidget {
  const RxTableRow({
    super.key,
    required this.number,
    required this.rx,
    this.review,
  });

  final int number;
  final RxEntity rx;

  /// A checkbox in place of the number, and buttons to approve or reject.
  /// Null when the row can't be reviewed.
  final RxRowReview? review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final date = MaterialLocalizations.of(context).formatShortDate(rx.date);
    final brandName = rx.brandName;
    final review = this.review;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: review?.selected ?? false
            ? colors.primaryContainer.withValues(alpha: 0.35)
            : null,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: TableCells(
        number: review == null
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('$number', style: text.bodyMedium),
              )
            : RxRowCheckbox(
                value: review.selected,
                onChanged: review.busy ? null : review.onSelected,
                semanticLabel: 'Select entry $number',
              ),
        main: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              date,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (brandName != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                brandName,
                style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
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
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: RxStatusBadge(rx.status),
                ),
                if (review != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _ReviewButtons(review),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewButtons extends StatelessWidget {
  const _ReviewButtons(this.review);

  final RxRowReview review;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (review.busy) {
      return const SizedBox.square(
        dimension: 32,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    ButtonStyle style(Color background, Color foreground) =>
        IconButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: const Size.square(32),
          fixedSize: const Size.square(32),
          padding: EdgeInsets.zero,
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Approve',
          onPressed: review.onApproved,
          icon: const Icon(Icons.check_rounded, size: 18),
          style: style(colors.secondaryContainer, colors.onSecondaryContainer),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          tooltip: 'Reject',
          onPressed: review.onRejected,
          icon: const Icon(Icons.close_rounded, size: 18),
          style: style(colors.errorContainer, colors.onErrorContainer),
        ),
      ],
    );
  }
}

class RxStatusBadge extends StatelessWidget {
  const RxStatusBadge(this.status, {super.key});

  final RxStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (background, foreground) = switch (status) {
      RxStatus.pending => (colors.primaryContainer, colors.onPrimaryContainer),
      RxStatus.approved => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      RxStatus.disapproved => (colors.errorContainer, colors.onErrorContainer),
    };

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Text(
          status.label,
          style: theme.textTheme.bodySmall?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
