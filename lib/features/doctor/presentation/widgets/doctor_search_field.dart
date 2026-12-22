import 'dart:async';

import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

class DoctorSearchField extends StatefulWidget {
  const DoctorSearchField({
    super.key,
    required this.onSearched,
    this.hintText = 'Search by name, master ID, chamber ID',
  });

  /// Called once typing pauses, at once on submit or when the field is
  /// cleared (with an empty text). Not called again for the same text.
  final ValueChanged<String> onSearched;

  /// Says what the search looks in.
  final String hintText;

  /// How long typing must pause before searching.
  static const debounce = Duration(milliseconds: 400);

  @override
  State<DoctorSearchField> createState() => _DoctorSearchFieldState();
}

class _DoctorSearchFieldState extends State<DoctorSearchField> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _lastSearch = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _emit() {
    _debounce?.cancel();
    final search = _controller.text.trim();
    if (search == _lastSearch) return;
    _lastSearch = search;
    widget.onSearched(search);
  }

  void _search() {
    FocusScope.of(context).unfocus();
    _emit();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    // Clearing the field shows all doctors again, without waiting
    if (value.trim().isEmpty) return _emit();
    _debounce = Timer(DoctorSearchField.debounce, _emit);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.full),
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    return TextField(
      controller: _controller,
      // Small enough for the whole hint on most phones
      style: theme.textTheme.bodyMedium?.copyWith(letterSpacing: 0),
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _search(),
      onChanged: _onChanged,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintMaxLines: 1,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.outline, width: 1.5),
        ),
        prefixIcon: Icon(Icons.search_rounded, color: colors.outline),
        suffixIcon: IconButton(
          tooltip: 'Search',
          onPressed: _search,
          icon: Icon(
            Icons.arrow_forward_rounded,
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
