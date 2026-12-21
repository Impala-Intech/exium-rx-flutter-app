import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The full Exium MUPS logo. Its navy and black lettering needs a light
/// background, so in dark mode it sits on a white plate.
class ExiumLogo extends StatelessWidget {
  const ExiumLogo({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/logo/Exium-Mups.png',
      width: width,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Exium MUPS',
    );
    if (Theme.of(context).brightness == Brightness.light) return logo;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: logo,
      ),
    );
  }
}
