import 'package:material_ui/material_ui.dart';

/// The web app's palette: the oklch variables in exium-rx-web/app/globals.css,
/// converted to sRGB. Names follow the web's; keep the two in step.
abstract class AppColors {
  // Light (:root)
  static const Color background = Color(0xFFFFFFFF);
  static const Color foreground = Color(0xFF090B0C);
  static const Color card = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFFFDC700);
  static const Color primaryForeground = Color(0xFF733E0A);
  static const Color secondary = Color(0xFF3730A5);
  static const Color secondaryForeground = Color(0xFFF4F4F5);
  static const Color muted = Color(0xFFF1F3F3);
  static const Color mutedForeground = Color(0xFF67787C);
  static const Color destructive = Color(0xFFE7000B);
  static const Color border = Color(0xFFE3E7E8);
  static const Color ring = Color(0xFF9CA8AB);
  static const Color sidebar = Color(0xFFF9FBFB);

  // Dark (.dark)
  static const Color darkBackground = Color(0xFF090B0C);
  static const Color darkForeground = Color(0xFFF9FBFB);
  static const Color darkCard = Color(0xFF161B1D);
  static const Color darkPrimary = Color(0xFFF0B100);
  static const Color darkPrimaryForeground = Color(0xFF733E0A);
  static const Color darkSecondary = Color(0xFF4F46E5);
  static const Color darkMuted = Color(0xFF22292B);
  static const Color darkMutedForeground = Color(0xFF9CA8AB);
  static const Color darkDestructive = Color(0xFFFF6467);
  static const Color darkBorder = Color(0x1AFFFFFF);
  static const Color darkRing = Color(0xFF67787C);

  /// Not in the web palette: [darkSecondary] is too dim to read as text on
  /// [darkBackground], so dark mode text uses this lighter indigo.
  static const Color darkSecondaryText = Color(0xFF818CF8);

  /// Not in the web palette: the green of a quantity above zero.
  static const Color success = Color(0xFF15803D);
  static const Color darkSuccess = Color(0xFF4ADE80);

  /// The orange in the Exium logo.
  static const Color logoOrange = Color(0xFFF16625);
}
