import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// The look of a pane of glass: see-through, with a bright edge. Its color
/// is that of the card theme. Without a shadow, which would show through.
BoxDecoration glassDecoration(
  BuildContext context, {
  required BorderRadius borderRadius,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return BoxDecoration(
    color: theme.cardTheme.color,
    borderRadius: borderRadius,
    border: Border.all(
      color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.9),
    ),
  );
}

/// A pane of glass that blurs what is behind it.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.borderRadius, required this.child});

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: borderRadius,
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
      child: DecoratedBox(
        decoration: glassDecoration(context, borderRadius: borderRadius),
        // For the ink of what is inside
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
  );
}
