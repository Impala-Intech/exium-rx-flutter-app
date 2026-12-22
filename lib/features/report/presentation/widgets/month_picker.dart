import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Dec 2026", short enough for a column of a table.
String shortMonthLabel(DateTime month) =>
    '${_monthNames[month.month - 1]} ${month.year}';

/// The 1st of the month before [month].
DateTime previousMonth(DateTime month) => DateTime(month.year, month.month - 1);

final _firstMonth = DateTime(2020);

/// Asks for a month, from 2020 up to this one. Null when it was cancelled.
/// The result is the 1st of the month.
Future<DateTime?> showMonthPicker(
  BuildContext context, {
  required DateTime initial,
  String title = 'Select month',
}) => showDialog<DateTime>(
  context: context,
  builder: (context) => _MonthPicker(initial: initial, title: title),
);

class _MonthPicker extends StatefulWidget {
  const _MonthPicker({required this.initial, required this.title});

  final DateTime initial;
  final String title;

  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  late int _year = widget.initial.year;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final last = DateTime(now.year, now.month);

    return AlertDialog(
      title: Text(widget.title),
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous year',
                  onPressed: _year > _firstMonth.year
                      ? () => setState(() => _year--)
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    '$_year',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Next year',
                  onPressed: _year < last.year
                      ? () => setState(() => _year++)
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              childAspectRatio: 2.2,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var month = 1; month <= 12; month++)
                  Builder(
                    builder: (context) {
                      final value = DateTime(_year, month);
                      final isSelected = value == widget.initial;
                      final onPressed = value.isAfter(last)
                          ? null
                          : () => Navigator.pop(context, value);
                      final label = Text(_monthNames[month - 1]);
                      return isSelected
                          ? FilledButton(onPressed: onPressed, child: label)
                          : OutlinedButton(
                              onPressed: onPressed,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: colors.outlineVariant),
                              ),
                              child: label,
                            );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
