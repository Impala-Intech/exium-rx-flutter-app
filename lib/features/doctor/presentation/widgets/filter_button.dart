import 'package:material_ui/material_ui.dart';

/// Shows the value of a filter and opens its picker.
class FilterButton extends StatelessWidget {
  const FilterButton({
    super.key,
    required this.icon,
    required this.placeholder,
    required this.value,
    this.clearTooltip,
    required this.onPressed,
    this.onCleared,
  });

  final IconData icon;
  final String placeholder;

  /// Null when the filter is not set.
  final String? value;
  final String? clearTooltip;
  final VoidCallback onPressed;

  /// Null when it can only be changed.
  final VoidCallback? onCleared;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSet = value != null;
    final foreground = isSet ? colors.onPrimaryContainer : colors.onSurface;

    return InputChip(
      avatar: Icon(icon, color: foreground),
      label: Text(value ?? placeholder, overflow: TextOverflow.ellipsis),
      labelStyle: theme.textTheme.bodyMedium?.copyWith(color: foreground),
      backgroundColor: isSet ? colors.primaryContainer : theme.cardTheme.color,
      side: BorderSide(color: isSet ? colors.primary : colors.outlineVariant),
      shape: const StadiumBorder(),
      onPressed: onPressed,
      deleteIcon: const Icon(Icons.close_rounded, size: 18),
      deleteIconColor: foreground,
      deleteButtonTooltipMessage: clearTooltip,
      onDeleted: isSet ? onCleared : null,
    );
  }
}

final _firstRxDate = DateTime(2020);

/// Asks for the dates of a filter. Null when it was cancelled.
Future<DateTimeRange?> pickRxDates(
  BuildContext context, {
  DateTime? from,
  DateTime? to,
}) => showDateRangePicker(
  context: context,
  firstDate: _firstRxDate,
  lastDate: DateTime.now(),
  initialDateRange: from != null && to != null
      ? DateTimeRange(start: from, end: to)
      : null,
  helpText: 'Select dates',
  saveText: 'Apply',
);

/// The value of a [FilterButton] for the dates; null when they are not set.
String? rxDatesLabel(BuildContext context, DateTime? from, DateTime? to) {
  if (from == null || to == null) return null;
  final format = MaterialLocalizations.of(context).formatShortDate;
  return from == to ? format(from) : '${format(from)} – ${format(to)}';
}
