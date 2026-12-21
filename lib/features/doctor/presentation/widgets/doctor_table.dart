import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/quantity_stepper.dart';
import 'package:material_ui/material_ui.dart';

/// The columns shared by the header and the rows.
class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.number,
    required this.name,
    required this.entry,
  });

  final Widget number;
  final Widget name;
  final Widget entry;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(
      color: Theme.of(context).colorScheme.outlineVariant,
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 36, child: Center(child: number)),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border(left: line, right: line),
              ),
              padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
              alignment: Alignment.centerLeft,
              child: name,
            ),
          ),
          SizedBox(
            width: 136,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Center(child: entry),
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorTableHeader extends StatelessWidget {
  const DoctorTableHeader({
    super.key,
    required this.day,
    required this.onDayChanged,
  });

  final RxDay day;
  final ValueChanged<RxDay> onDayChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    return _TableRow(
      number: Text('#', style: style),
      name: Text('Doctor Name', style: style),
      entry: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: colors.primary),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<RxDay>(
            value: day,
            isExpanded: true,
            borderRadius: BorderRadius.circular(AppRadius.md),
            padding: const EdgeInsets.only(
              left: AppSpacing.sm + AppSpacing.xs,
              right: AppSpacing.xs,
            ),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w500,
            ),
            items: [
              for (final day in RxDay.values)
                DropdownMenuItem(
                  value: day,
                  child: _DayLabel(day),
                ),
            ],
            onChanged: (day) => onDayChanged(day!),
          ),
        ),
      ),
    );
  }
}

/// "Today" above its date.
class _DayLabel extends StatelessWidget {
  const _DayLabel(this.day);

  final RxDay day;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context).formatShortMonthDay(day.date);

    // The dropdown has a fixed height, also with large text
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(day.label),
          Text(
            date,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorTableRow extends StatelessWidget {
  const DoctorTableRow({
    super.key,
    required this.number,
    required this.doctor,
    required this.quantity,
    required this.minQuantity,
    required this.isSaving,
    required this.onOpen,
    required this.onQuantityChanged,
  });

  final int number;
  final DoctorEntity doctor;

  /// Null while it loads.
  final int? quantity;
  final int minQuantity;

  /// Whether [quantity] is not saved yet.
  final bool isSaving;
  final VoidCallback onOpen;
  final ValueChanged<int?> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final chamber = doctor.chamber?.trim() ?? '';

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: _TableRow(
        number: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$number', style: text.bodyMedium),
        ),
        name: Semantics(
          button: true,
          child: InkWell(
            onTap: onOpen,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.fullName,
                  style: text.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
                if (chamber.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    chamber,
                    // The details show all of it
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        entry: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QuantityStepper(
              label: 'quantity for ${doctor.fullName}',
              quantity: quantity,
              min: minQuantity,
              onChanged: onQuantityChanged,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    '${quantity ?? '…'} Qty.',
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                if (isSaving) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.sync_rounded,
                    size: 14,
                    color: colors.onSurfaceVariant,
                    semanticLabel: 'Saving',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
