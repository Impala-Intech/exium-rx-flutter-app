import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:flutter/services.dart';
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

/// A doctor with the quantity of the day. The entry button opens a line below
/// it for a new number.
class DoctorTableRow extends StatefulWidget {
  const DoctorTableRow({
    super.key,
    required this.number,
    required this.doctor,
    required this.day,
    required this.quantity,
    required this.isSaving,
    required this.onOpen,
    required this.onEntryAdded,
  });

  final int number;
  final DoctorEntity doctor;
  final RxDay day;

  /// Null while it loads.
  final int? quantity;

  /// Whether [quantity] is not saved yet.
  final bool isSaving;
  final VoidCallback onOpen;

  /// Called with the number to add to [quantity].
  final ValueChanged<int> onEntryAdded;

  @override
  State<DoctorTableRow> createState() => _DoctorTableRowState();
}

class _DoctorTableRowState extends State<DoctorTableRow>
    with AutomaticKeepAliveClientMixin {
  bool _isEntering = false;

  // Scrolling away would lose the number that was typed
  @override
  bool get wantKeepAlive => _isEntering;

  void _setEntering(bool value) {
    setState(() => _isEntering = value);
    updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final doctor = widget.doctor;
    final quantity = widget.quantity;
    final chamber = doctor.chamber?.trim() ?? '';

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Column(
        children: [
          _TableRow(
            number: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('${widget.number}', style: text.bodyMedium),
            ),
            name: Semantics(
              button: true,
              child: InkWell(
                onTap: widget.onOpen,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        '${quantity ?? '…'} Qty.',
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: quantity == null || quantity == 0
                              ? colors.onSurfaceVariant
                              : colors.onSurface,
                        ),
                      ),
                    ),
                    if (widget.isSaving) ...[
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
                const SizedBox(height: AppSpacing.xs),
                Tooltip(
                  message: 'Add entry for ${doctor.fullName}',
                  child: FilledButton.icon(
                    onPressed: quantity == null || _isEntering
                        ? null
                        : () {
                            // It could cover the new line
                            ScaffoldMessenger.of(context)
                                .hideCurrentSnackBar();
                            _setEntering(true);
                          },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm + AppSpacing.xs,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                    label: const Text('Entry', maxLines: 1),
                  ),
                ),
              ],
            ),
          ),
          if (_isEntering)
            _EntryLine(
              doctorName: doctor.fullName,
              day: widget.day,
              canSave: quantity != null,
              onSave: (added) {
                _setEntering(false);
                widget.onEntryAdded(added);
              },
              onDelete: () => _setEntering(false),
            ),
        ],
      ),
    );
  }
}

/// The line for a new number, with a button to save and one to delete it.
class _EntryLine extends StatefulWidget {
  const _EntryLine({
    required this.doctorName,
    required this.day,
    required this.canSave,
    required this.onSave,
    required this.onDelete,
  });

  final String doctorName;
  final RxDay day;

  /// False while the quantity that the number is added to loads.
  final bool canSave;
  final ValueChanged<int> onSave;
  final VoidCallback onDelete;

  @override
  State<_EntryLine> createState() => _EntryLineState();
}

class _EntryLineState extends State<_EntryLine> {
  static const _maxDigits = 6;
  static const _max = 999999;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// 0 while the field is empty.
  int get _number => int.tryParse(_controller.text) ?? 0;

  /// Null when there is nothing to save.
  VoidCallback? get _save {
    final number = _number;
    return widget.canSave && number > 0 ? () => widget.onSave(number) : null;
  }

  void _setNumber(int number) => setState(() {
    final text = '$number';
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  });

  Widget _stepButton(IconData icon, String action, int number) => SizedBox(
    width: 36,
    height: 44,
    child: IconButton(
      padding: EdgeInsets.zero,
      iconSize: 20,
      tooltip: '$action entry for ${widget.doctorName}',
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const RoundedRectangleBorder(),
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      onPressed: number < 1 || number > _max ? null : () => _setNumber(number),
      icon: Icon(icon),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.4),
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        // Not in the columns, which are too narrow for the stepper on a small
        // phone
        child: Row(
          children: [
            Icon(
              Icons.subdirectory_arrow_right_rounded,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _stepper(theme)),
            const SizedBox(width: AppSpacing.xs),
            IconButton.filled(
              tooltip: 'Save entry for ${widget.doctorName}',
              style: IconButton.styleFrom(shape: shape),
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
            ),
            IconButton(
              tooltip: 'Delete entry for ${widget.doctorName}',
              style: IconButton.styleFrom(
                shape: shape,
                foregroundColor: colors.onErrorContainer,
                backgroundColor: colors.errorContainer,
              ),
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }

  /// The number field between a minus and a plus button.
  Widget _stepper(ThemeData theme) {
    final colors = theme.colorScheme;
    final number = _number;

    // The keyboard stays open while the buttons are tapped
    return TextFieldTapRegion(
      child: Container(
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.primary),
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            _stepButton(Icons.remove_rounded, 'Decrease', number - 1),
            Expanded(
              child: Semantics(
                label: 'New entry for ${widget.doctorName}',
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: true,
                  // Scrolls all of the line clear of the floating tabs
                  scrollPadding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(_maxDigits),
                  ],
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                  // A number pad on iOS has no button to close it
                  onTapOutside: (_) => _focusNode.unfocus(),
                  // For the buttons
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _save?.call(),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Qty. ${widget.day.label.toLowerCase()}',
                    hintMaxLines: 1,
                    hintStyle: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
            _stepButton(Icons.add_rounded, 'Increase', number + 1),
          ],
        ),
      ),
    );
  }
}
