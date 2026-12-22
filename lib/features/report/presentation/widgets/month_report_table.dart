import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/month_picker.dart';
import 'package:material_ui/material_ui.dart';

const _quantityWidth = 112.0;

// Two of them have to leave room for the doctor on a small phone
const _compareWidth = 76.0;

/// The columns of a month report: the total, or the totals of both months.
class MonthReportHeader extends StatelessWidget {
  const MonthReportHeader({super.key, required this.month, this.compareMonth});

  final DateTime month;

  /// Null when not comparing.
  final DateTime? compareMonth;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600);
    final compareMonth = this.compareMonth;
    Widget label(String text) =>
        Text(text, textAlign: TextAlign.center, style: style);

    return TableCells(
      number: Text('#', style: style),
      main: Text('Doctor', style: style),
      others: compareMonth == null
          ? [(width: _quantityWidth, child: label('Total Rx'))]
          : [
              (width: _compareWidth, child: label(shortMonthLabel(month))),
              (
                width: _compareWidth,
                child: label(shortMonthLabel(compareMonth)),
              ),
            ],
    );
  }
}

class MonthReportRow extends StatelessWidget {
  const MonthReportRow({super.key, required this.number, required this.doctor});

  final int number;
  final DoctorMonthRx doctor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final bold = text.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    final compareQuantity = doctor.compareQuantity;
    Widget quantity(int value) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text('$value', textAlign: TextAlign.center, style: bold),
    );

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
            Text(doctor.doctorName, style: bold),
            if (compareQuantity != null) ...[
              const SizedBox(height: AppSpacing.xs),
              RxChange(doctor.quantity - compareQuantity),
            ],
          ],
        ),
        others: compareQuantity == null
            ? [
                (
                  width: _quantityWidth,
                  child: Text(
                    '${doctor.quantity} Qty.',
                    textAlign: TextAlign.center,
                    style: bold,
                  ),
                ),
              ]
            : [
                (width: _compareWidth, child: quantity(doctor.quantity)),
                (width: _compareWidth, child: quantity(compareQuantity)),
              ],
      ),
    );
  }
}

/// How much more or less Rx a month has than the one it is compared with.
class RxChange extends StatelessWidget {
  const RxChange(this.change, {super.key, this.style});

  final int change;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (icon, color, label) = switch (change) {
      > 0 => (Icons.arrow_upward_rounded, colors.secondary, '+$change'),
      < 0 => (Icons.arrow_downward_rounded, colors.error, '−${-change}'),
      _ => (Icons.remove_rounded, colors.onSurfaceVariant, 'No change'),
    };
    final textStyle = (style ?? theme.textTheme.bodySmall)?.copyWith(
      color: color,
      fontWeight: FontWeight.w600,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: (textStyle?.fontSize ?? 12) + 2, color: color),
        const SizedBox(width: 2),
        Flexible(child: Text(label, style: textStyle)),
      ],
    );
  }
}

/// The total of the month, and of the month it is compared with.
class MonthReportTotals extends StatelessWidget {
  const MonthReportTotals({super.key, required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final compareMonth = report.compareMonth;
    final compareQuantity = report.compareQuantity;
    final doctors = report.doctors.where((doctor) => doctor.quantity > 0);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Total(
              label: '${shortMonthLabel(report.month)} Rx',
              value: Text('${report.quantity}'),
              background: colors.primaryContainer,
              foreground: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: compareMonth == null || compareQuantity == null
                ? _Total(
                    label: 'Doctors with Rx',
                    value: Text('${doctors.length}'),
                    background: colors.secondaryContainer,
                    foreground: colors.onSecondaryContainer,
                  )
                : _Total(
                    label:
                        'vs ${shortMonthLabel(compareMonth)}: '
                        '$compareQuantity',
                    value: RxChange(
                      report.quantity - compareQuantity,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    background: colors.secondaryContainer,
                    foreground: colors.onSecondaryContainer,
                  ),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Widget value;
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: DefaultTextStyle.merge(
                style: text.headlineMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
                child: value,
              ),
            ),
            Text(label, style: text.bodySmall?.copyWith(color: foreground)),
          ],
        ),
      ),
    );
  }
}
