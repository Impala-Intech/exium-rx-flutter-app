import 'package:material_ui/material_ui.dart';

/// A [Scaffold] on the [PageBackground].
class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomBar,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;

  /// Under the [body], such as actions on what is selected in it.
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) => PageBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: appBar,
      body: body,
      bottomNavigationBar: bottomBar,
    ),
  );
}

/// The web app's page gradient: the primary color at the bottom, fading to the
/// background at the top. See exium-rx-web's app/(mio)/layout.tsx. The glows on
/// it are not on the web; they give the glass something to show.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.child});

  final Widget child;

  static Widget _glow(
    Color color, {
    required Alignment center,
    required Widget child,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: center,
        radius: 0.9,
        colors: [color, color.withValues(alpha: 0)],
      ),
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            // Blended, so the page below doesn't show through in transitions
            Color.alphaBlend(
              colors.primary.withValues(alpha: 0.3),
              colors.surface,
            ),
            colors.surface,
          ],
        ),
      ),
      child: _glow(
        colors.secondary.withValues(alpha: 0.35),
        center: const Alignment(1.1, -0.7),
        child: _glow(
          colors.primary.withValues(alpha: 0.4),
          center: const Alignment(-1.2, 0.1),
          child: child,
        ),
      ),
    );
  }
}
