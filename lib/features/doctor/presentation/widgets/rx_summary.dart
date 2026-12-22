import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:material_ui/material_ui.dart';

/// The counts of the selected day.
class RxSummary extends StatelessWidget {
  const RxSummary({
    super.key,
    required this.day,
    required this.quantity,
    required this.doctors,
  });

  final RxDay day;

  /// Null while it loads.
  final int? quantity;

  /// How many doctors have a quantity. Null while it loads.
  final int? doctors;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Count(
              label: "${day.label}'s Rx",
              count: quantity,
              background: colors.primaryContainer,
              foreground: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _Count(
              label: 'Doctors with Rx',
              count: doctors,
              background: colors.secondaryContainer,
              foreground: colors.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.label,
    required this.count,
    required this.background,
    required this.foreground,
  });

  final String label;
  final int? count;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
        decoration: BoxDecoration(
          color: background.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${count ?? '…'}',
                style: text.headlineMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(label, style: text.bodySmall?.copyWith(color: foreground)),
          ],
        ),
      ),
    );
  }
}
