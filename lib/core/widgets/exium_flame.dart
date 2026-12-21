import 'dart:math' as math;

import 'package:exium_rx_app/core/config/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The flame that dots the "i" in the Exium logo, with the same outlines as
/// assets/logo/Exium-Mups-1.svg.
class ExiumFlame extends StatelessWidget {
  const ExiumFlame({
    super.key,
    required this.height,
    this.color = AppColors.secondary,
    this.coreColor = AppColors.primary,
  });

  final double height;
  final Color color;
  final Color coreColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(height * _FlamePainter.aspectRatio, height),
      painter: _FlamePainter(color, coreColor),
    );
  }
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.color, this.coreColor);

  final Color color;
  final Color coreColor;

  // The flame's box in the logo's coordinates
  static const _box = Rect.fromLTWH(123, 6.8, 17, 34.1);
  static final aspectRatio = _box.width / _box.height;

  static final _outer = Path()
    ..moveTo(129.4, 40.9)
    ..relativeCubicTo(0, 0, 1.8, -3.6, -4.2, -10.3)
    ..relativeCubicTo(-4.9, -5.5, 2.9, -20.8, 3.9, -23.8)
    ..relativeCubicTo(8.3, 9.7, 12.3, 16.1, 9.1, 24.3)
    ..cubicTo(134.8, 39.3, 129.4, 40.9, 129.4, 40.9)
    ..close();

  static final _core = Path()
    ..moveTo(131.3, 36.2)
    ..relativeCubicTo(0, 0, 0.9, -5.2, -1.5, -8.4)
    ..relativeCubicTo(-4.6, -6.5, -0.8, -12.5, -0.3, -14.5)
    ..relativeCubicTo(3.4, 6.4, 6.9, 9.4, 5.6, 14.8)
    ..relativeCubicTo(-1.3, 5.4, -3.5, 7.9, -3.5, 7.9)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / _box.width, size.height / _box.height)
      ..translate(-_box.left, -_box.top)
      ..drawPath(_outer, Paint()..color = color)
      ..drawPath(_core, Paint()..color = coreColor);
  }

  @override
  bool shouldRepaint(_FlamePainter old) =>
      old.color != color || old.coreColor != coreColor;
}

/// A flickering [ExiumFlame], as a loading indicator. It holds still when the
/// device asks for reduced motion.
class ExiumFlameLoader extends StatefulWidget {
  const ExiumFlameLoader({super.key, this.height = 56, required this.color});

  final double height;
  final Color color;

  @override
  State<ExiumFlameLoader> createState() => _ExiumFlameLoaderState();
}

class _ExiumFlameLoaderState extends State<ExiumFlameLoader>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value * 2 * math.pi;
          // Rooted at the bottom, like a real flame
          return Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.skewX(0.1 * math.sin(t))
              ..scaleByDouble(1, 1 + 0.08 * math.sin(2 * t), 1, 1),
            child: child,
          );
        },
        child: ExiumFlame(height: widget.height, color: widget.color),
      ),
    );
  }
}
