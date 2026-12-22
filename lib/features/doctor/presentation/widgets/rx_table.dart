import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:material_ui/material_ui.dart';

const _quantityWidth = 112.0;

class RxTableHeader extends StatelessWidget {
  const RxTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    return TableCells(
      number: Text('#', style: style),
      main: Text('Date', style: style),
      others: [
        (width: _quantityWidth, child: Text('Rx', style: style)),
      ],
    );
  }
}

class RxTableRow extends StatelessWidget {
  const RxTableRow({super.key, required this.number, required this.rx});

  final int number;
  final RxEntity rx;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final date = MaterialLocalizations.of(context).formatShortDate(rx.date);
    final brandName = rx.brandName;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: TableCells(
        number: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$number', style: text.bodyMedium),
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
                  child: _StatusBadge(rx.status),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);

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
