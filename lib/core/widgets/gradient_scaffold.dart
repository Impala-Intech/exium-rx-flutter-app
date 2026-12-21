import 'package:material_ui/material_ui.dart';

/// A [Scaffold] on the web app's page gradient: the primary color at the
/// bottom, fading to the background at the top. See exium-rx-web's
/// app/(mio)/layout.tsx.
class GradientScaffold extends StatelessWidget {
  const GradientScaffold({super.key, this.appBar, required this.body});

  final PreferredSizeWidget? appBar;
  final Widget body;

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
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar,
        body: body,
      ),
    );
  }
}
