import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A number field between a minus and a plus button.
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.label,
    required this.quantity,
    required this.min,
    required this.onChanged,
  });

  /// For screen readers.
  final String label;

  /// Null while it loads, which disables the stepper.
  final int? quantity;
  final int min;

  /// Null when the field was emptied and there is no new quantity.
  final ValueChanged<int?> onChanged;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  static const _maxDigits = 6;
  static const _max = 999999;

  late final _controller = TextEditingController(text: _text);
  final _focusNode = FocusNode();

  String get _text => '${widget.quantity ?? ''}';

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(QuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An empty field is left alone while the user is typing
    final isTyping = _focusNode.hasFocus && _controller.text.isEmpty;
    if (!isTyping && int.tryParse(_controller.text) != widget.quantity) {
      _showQuantity();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      // Typing replaces the quantity
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    } else {
      _showQuantity();
    }
  }

  void _showQuantity() => _controller.value = TextEditingValue(
    text: _text,
    selection: TextSelection.collapsed(offset: _text.length),
  );

  Widget _button(IconData icon, String tooltip, int? quantity) => SizedBox(
    width: 36,
    height: 40,
    child: IconButton(
      padding: EdgeInsets.zero,
      iconSize: 20,
      tooltip: '$tooltip ${widget.label}',
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const RoundedRectangleBorder(),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      onPressed: quantity == null
          ? null
          : () {
              // Also when the field is empty
              _controller.text = '$quantity';
              widget.onChanged(quantity);
            },
      icon: Icon(icon),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final quantity = widget.quantity;

    return Container(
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
          _button(
            Icons.remove_rounded,
            'Decrease',
            quantity != null && quantity > widget.min ? quantity - 1 : null,
          ),
          Expanded(
            child: Semantics(
              label: widget.label,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: quantity != null,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_maxDigits),
                ],
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
                // A number pad on iOS has no button to close it
                onTapOutside: (_) => _focusNode.unfocus(),
                onChanged: (text) => widget.onChanged(int.tryParse(text)),
                decoration: const InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
          _button(
            Icons.add_rounded,
            'Increase',
            quantity != null && quantity < _max ? quantity + 1 : null,
          ),
        ],
      ),
    );
  }
}
