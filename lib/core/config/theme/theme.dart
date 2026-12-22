import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";
import "package:exium_rx_app/core/config/theme/app_colors.dart";
import "package:exium_rx_app/core/config/theme/app_spacing.dart";

class MaterialTheme {
  final TextTheme textTheme;

  const MaterialTheme(this.textTheme);

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.primaryForeground,
      primaryContainer: Color(0xFFFFF4CC), // primary at 20%
      onPrimaryContainer: AppColors.primaryForeground,
      secondary: AppColors.secondary,
      onSecondary: AppColors.secondaryForeground,
      secondaryContainer: Color(0xFFEBEAF6), // secondary at 10%
      onSecondaryContainer: AppColors.secondary,
      tertiary: AppColors.logoOrange,
      onTertiary: AppColors.foreground,
      tertiaryContainer: Color(0xFFFDE8DE), // logo orange at 15%
      onTertiaryContainer: AppColors.primaryForeground,
      error: AppColors.destructive,
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFDE6E7), // destructive at 10%
      onErrorContainer: Color(0xFF9F0712),
      surface: AppColors.background,
      onSurface: AppColors.foreground,
      onSurfaceVariant: AppColors.mutedForeground,
      outline: AppColors.ring,
      outlineVariant: AppColors.border,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: AppColors.darkCard,
      onInverseSurface: AppColors.darkForeground,
      inversePrimary: AppColors.darkPrimary,
      surfaceTint: AppColors.primary,
      surfaceDim: AppColors.border,
      surfaceBright: AppColors.background,
      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.sidebar,
      surfaceContainer: AppColors.muted,
      surfaceContainerHigh: Color(0xFFEAEDEE), // between muted and border
      surfaceContainerHighest: AppColors.border,
    );
  }

  ThemeData light() {
    return theme(lightScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkPrimaryForeground,
      primaryContainer: Color(0xFF372C0A), // primary at 20%
      onPrimaryContainer: AppColors.primary,
      secondary: AppColors.darkSecondary,
      // The web's dark secondary-foreground is unreadable on its secondary
      onSecondary: AppColors.secondaryForeground,
      secondaryContainer: Color(0xFF1E1D4D), // secondary at 30%
      onSecondaryContainer: AppColors.darkForeground,
      tertiary: AppColors.logoOrange,
      onTertiary: AppColors.foreground,
      tertiaryContainer: Color(0xFF371D11), // logo orange at 20%
      onTertiaryContainer: AppColors.darkForeground,
      error: AppColors.darkDestructive,
      onError: AppColors.darkBackground,
      errorContainer: Color(0xFF3A1D1E), // destructive at 20%
      onErrorContainer: AppColors.darkDestructive,
      surface: AppColors.darkBackground,
      onSurface: AppColors.darkForeground,
      onSurfaceVariant: AppColors.darkMutedForeground,
      outline: AppColors.darkRing,
      outlineVariant: AppColors.darkBorder,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: AppColors.darkForeground,
      onInverseSurface: AppColors.foreground,
      inversePrimary: AppColors.primary,
      surfaceTint: AppColors.darkPrimary,
      surfaceDim: AppColors.darkBackground,
      surfaceBright: AppColors.darkMuted,
      surfaceContainerLowest: AppColors.darkBackground,
      surfaceContainerLow: AppColors.darkCard,
      surfaceContainer: AppColors.darkCard,
      surfaceContainerHigh: AppColors.darkMuted,
      surfaceContainerHighest: AppColors.darkMuted,
    );
  }

  ThemeData dark() {
    return theme(darkScheme());
  }

  // The web's text-secondary: page titles, links and outlined buttons
  static Color _secondaryText(ColorScheme colorScheme) =>
      colorScheme.brightness == Brightness.dark
      ? AppColors.darkSecondaryText
      : colorScheme.secondary;

  ThemeData theme(ColorScheme colorScheme) => ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    colorScheme: colorScheme,
    textTheme: textTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      // Transparent, so the page gradient shows behind it
      backgroundColor: Colors.transparent,
      // Can't be worked out from a transparent background
      systemOverlayStyle: colorScheme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      foregroundColor: _secondaryText(colorScheme),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style:
          ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            overlayColor: colorScheme.primary.withValues(alpha: 0.7),
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            textStyle: textTheme.bodyLarge,
          ).copyWith(
            elevation: WidgetStateProperty.resolveWith<double>((states) {
              if (states.contains(WidgetState.pressed)) {
                return 2;
              }
              return 0;
            }),
          ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _secondaryText(colorScheme),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        side: BorderSide(color: colorScheme.primary),
        textStyle: textTheme.bodyLarge,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _secondaryText(colorScheme),
        textStyle: textTheme.bodyLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      // See-through, so it also fits on glass
      fillColor: colorScheme.onSurface.withValues(alpha: 0.05),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xs,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: colorScheme.outline, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
      labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      // See-through, for the glass on the page gradient
      color: colorScheme.brightness == Brightness.dark
          ? AppColors.darkCard.withValues(alpha: 0.6)
          : AppColors.card.withValues(alpha: 0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
      space: AppSpacing.lg,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: _secondaryText(colorScheme),
    ),
  );
}
