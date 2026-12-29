import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Approves or rejects the selected entries together, after asking.
class RxReviewBar extends StatelessWidget {
  const RxReviewBar({
    super.key,
    required this.count,
    required this.quantity,
    this.label,
    this.canReject = true,
    required this.busy,
    required this.onReviewed,
    required this.onCleared,
  });

  /// How many entries are selected. Not 0.
  final int count;

  /// Their total.
  final int quantity;

  /// What is selected. Null shows the [count].
  final String? label;
  final bool canReject;

  /// While the review of some of them is being saved.
  final bool busy;
  final ValueChanged<RxStatus> onReviewed;
  final VoidCallback onCleared;

  Future<void> _review(BuildContext context, RxStatus status) async {
    final confirmed = await showRxReviewDialog(
      context,
      count: count,
      quantity: quantity,
      status: status,
    );
    if (confirmed != true) return;
    onReviewed(status);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainer,
      elevation: 3,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xs,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Clear selection',
                    onPressed: busy ? null : onCleared,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: Text(
                      label ?? '$count selected',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  if (busy)
                    const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else ...[
                    if (canReject) ...[
                      OutlinedButton(
                        onPressed: () => _review(context, RxStatus.disapproved),
                        style: OutlinedButton.styleFrom(
                          // The theme's is as wide as it can be, which is
                          // infinite in a row
                          minimumSize: const Size(64, 40),
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
                        ),
                        child: const Text('Reject'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    FilledButton(
                      onPressed: () => _review(context, RxStatus.approved),
                      child: const Text('Approve'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks before several entries are approved or rejected. True when confirmed.
Future<bool?> showRxReviewDialog(
  BuildContext context, {
  required int count,
  required int quantity,
  required RxStatus status,
}) {
  final approve = status == RxStatus.approved;
  final noun = count == 1 ? 'Rx entry' : 'Rx entries';
  final verb = approve ? 'Approve' : 'Reject';

  return showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return AlertDialog(
        icon: Icon(
          approve ? Icons.task_alt_rounded : Icons.cancel_outlined,
          color: approve ? colors.primary : colors.error,
        ),
        title: Text('$verb $count $noun?'),
        content: Text(
          '$quantity Qty. in total. '
          "The MIO can't edit ${count == 1 ? 'it' : 'them'} after this.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: approve
                ? null
                : FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  ),
            child: Text(verb),
          ),
        ],
      );
    },
  );
}
