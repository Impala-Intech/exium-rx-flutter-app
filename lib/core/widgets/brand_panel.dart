import 'package:exium_rx_app/core/config/theme/app_colors.dart';
import 'package:exium_rx_app/core/widgets/exium_flame.dart';
import 'package:material_ui/material_ui.dart';

/// An indigo panel with an oversized logo flame cropped by its right edge.
/// The indigo is the same in light and dark mode; use white text on it.
class BrandPanel extends StatelessWidget {
  const BrandPanel({
    super.key,
    required this.child,
    required this.flameHeight,
    this.borderRadius = BorderRadius.zero,
  });

  final Widget child;
  final double flameHeight;
  final BorderRadius borderRadius;

  static const _flameColor = Color(0xFF4C45BD);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: AppColors.secondary,
        child: Stack(
          children: [
            Positioned(
              right: -flameHeight * 0.06,
              top: -flameHeight * 0.12,
              child: ExcludeSemantics(
                child: Transform.rotate(
                  angle: 0.2,
                  child: ExiumFlame(height: flameHeight, color: _flameColor),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
