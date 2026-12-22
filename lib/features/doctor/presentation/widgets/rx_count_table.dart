import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:material_ui/material_ui.dart';

const _quantityWidth = 112.0;

/// A table with only a name and its total Rx count.
class RxCountHeader extends StatelessWidget {
  const RxCountHeader({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    return TableCells(
      number: Text('#', style: style),
      main: Text(label, style: style),
      others: [
        (width: _quantityWidth, child: Text('Total Rx', style: style)),
      ],
    );
  }
}

class RxCountRow extends StatelessWidget {
  const RxCountRow({
    super.key,
    required this.number,
    required this.label,
    required this.quantity,
    this.onOpen,
  });

  final int number;
  final String label;
  final int quantity;

  /// Null when there is nothing to open.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final bold = text.bodyMedium?.copyWith(fontWeight: FontWeight.w600);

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
            Expanded(child: Text(label, style: bold)),
            if (onOpen != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
            ],
          ],
        ),
        others: [
          (
            width: _quantityWidth,
            child: Text(
              '$quantity Qty.',
              textAlign: TextAlign.center,
              style: bold,
            ),
          ),
        ],
      ),
    );
    if (onOpen == null) return row;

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
