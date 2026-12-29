import 'package:exium_rx_app/core/config/theme/app_colors.dart';
import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const _entryWidth = 144.0;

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

    return TableCells(
      number: Text('#', style: style),
      main: Text('Doctor Name', style: style),
      others: [
        (
          width: _entryWidth,
          child: DecoratedBox(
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
                    DropdownMenuItem(value: day, child: _DayLabel(day)),
                ],
                onChanged: (day) => onDayChanged(day!),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Today" above its date.
class _DayLabel extends StatelessWidget {
  const _DayLabel(this.day);

  final RxDay day;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatShortMonthDay(day.date);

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

/// A doctor with a field for the quantity of the day.
class DoctorTableRow extends StatelessWidget {
  const DoctorTableRow({
    super.key,
    required this.number,
    required this.doctor,
    required this.quantity,
    required this.isSaving,
    required this.onOpen,
    required this.onQuantityChanged,
  });

  final int number;
  final DoctorEntity doctor;

  /// Null while it loads.
  final int? quantity;

  /// Whether [quantity] is not saved yet.
  final bool isSaving;
  final VoidCallback onOpen;

  /// Called for every digit and tap with the new total, or with null when the field
  /// was emptied.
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
      child: TableCells(
        number: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$number', style: text.bodyMedium),
        ),
        main: Semantics(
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
        others: [
          (
            width: _entryWidth,
            child: _QuantityField(
              doctorName: doctor.fullName,
              quantity: quantity,
              isSaving: isSaving,
              onChanged: onQuantityChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// The quantity between a minus and a plus button.
class _QuantityField extends StatefulWidget {
  const _QuantityField({
    required this.doctorName,
    required this.quantity,
    required this.isSaving,
    required this.onChanged,
  });

  final String doctorName;
  final int? quantity;
  final bool isSaving;
  final ValueChanged<int?> onChanged;

  @override
  State<_QuantityField> createState() => _QuantityFieldState();
}

class _QuantityFieldState extends State<_QuantityField> {
  static const _maxDigits = 6;
  static const _max = 999999;

  late final _controller = TextEditingController(
    text: widget.quantity?.toString(),
  );
  late final _focusNode = FocusNode()..addListener(_onFocusChanged);

  @override
  void didUpdateWidget(_QuantityField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final quantity = widget.quantity;
    // Emptied to type another number
    final isEmptied =
        _focusNode.hasFocus &&
        _controller.text.isEmpty &&
        oldWidget.quantity != null;
    // Such as another day, or a quantity that couldn't be saved
    if (!isEmptied && int.tryParse(_controller.text) != quantity) {
      _show(quantity);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _show(int? quantity) {
    final text = quantity?.toString() ?? '';
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      // Typing replaces the quantity
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    } else {
      // An emptied field shows the quantity again, and "007" becomes "7"
      _show(int.tryParse(_controller.text) ?? widget.quantity);
    }
  }

  /// 0 while the field is empty.
  int get _number => int.tryParse(_controller.text) ?? 0;

  void _step(int by) {
    final number = _number + by;
    if (number < 0 || number > _max) return;
    setState(() => _show(number));
    widget.onChanged(number);
  }

  Widget _stepButton(IconData icon, String action, int by) {
    final colors = Theme.of(context).colorScheme;
    final number = _number + by;
    final isEnabled = widget.quantity != null && number >= 0 && number <= _max;

    return SizedBox(
      width: 34,
      height: 44,
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 20,
        tooltip: '$action quantity for ${widget.doctorName}',
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const RoundedRectangleBorder(),
          foregroundColor: colors.onPrimaryContainer,
          backgroundColor: colors.primaryContainer,
        ),
        onPressed: isEnabled ? () => _step(by) : null,
        icon: Icon(icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
            _stepButton(Icons.remove_rounded, 'Decrease', -1),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _field(),
                  if (widget.isSaving)
                    Positioned(
                      top: 0,
                      right: 2,
                      child: IgnorePointer(
                        child: Icon(
                          Icons.sync_rounded,
                          size: 12,
                          color: colors.onSurfaceVariant,
                          semanticLabel: 'Saving',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            _stepButton(Icons.add_rounded, 'Increase', 1),
          ],
        ),
      ),
    );
  }

  Widget _field() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final quantity = widget.quantity;

    return Semantics(
      label: 'Quantity for ${widget.doctorName}',
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        enabled: quantity != null,
        // Scrolls the field clear of the floating tabs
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
          color: quantity == null || quantity == 0
              ? colors.onSurfaceVariant
              : theme.brightness == Brightness.dark
              ? AppColors.darkSuccess
              : AppColors.success,
        ),
        // A number pad on iOS has no button to close it
        onTapOutside: (_) => _focusNode.unfocus(),
        onChanged: (text) {
          // For the buttons
          setState(() {});
          widget.onChanged(int.tryParse(text));
        },
        decoration: InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          hintText: quantity == null ? '…' : 'Qty.',
          hintMaxLines: 1,
          hintStyle: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
