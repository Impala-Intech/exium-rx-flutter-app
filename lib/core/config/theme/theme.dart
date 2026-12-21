import "package:material_ui/material_ui.dart";
import "package:exium_rx_app/core/config/theme/app_colors.dart";
import "package:exium_rx_app/core/config/theme/app_spacing.dart";

class MaterialTheme {
  final TextTheme textTheme;

  const MaterialTheme(this.textTheme);

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xfffdc700),
      surfaceTint: Color(0xff745b0c),
      onPrimary: Color(0xff733e0a),
      primaryContainer: Color(0xffffdf90),
      onPrimaryContainer: Color(0xff584400),
      secondary: Color(0xFF4B2FA5),
      onSecondary: Color(0xFFF6F6F7),
      secondaryContainer: Color(0xfff2e1bb),
      onSecondaryContainer: Color(0xff51462a),
      tertiary: Color(0xff476649),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xffc9ecc8),
      onTertiaryContainer: Color(0xff304d33),
      error: Color(0xffba1a1a),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffffdad6),
      onErrorContainer: Color(0xff93000a),
      surface: Color(0xfffff8f1),
      onSurface: Color(0xFF252525),
      onSurfaceVariant: Color(0xff4c4639),
      outline: Color(0xff7e7667),
      outlineVariant: Color(0xffcfc5b4),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff343027),
      inversePrimary: Color(0xffe4c36c),
      primaryFixed: Color(0xffffdf90),
      onPrimaryFixed: Color(0xff241a00),
      primaryFixedDim: Color(0xffe4c36c),
      onPrimaryFixedVariant: Color(0xff584400),
      secondaryFixed: Color(0xfff2e1bb),
      onSecondaryFixed: Color(0xff231b04),
      secondaryFixedDim: Color(0xffd5c5a0),
      onSecondaryFixedVariant: Color(0xff51462a),
      tertiaryFixed: Color(0xffc9ecc8),
      onTertiaryFixed: Color(0xff04210b),
      tertiaryFixedDim: Color(0xffaecfad),
      onTertiaryFixedVariant: Color(0xff304d33),
      surfaceDim: Color(0xffe1d9cc),
      surfaceBright: Color(0xfffff8f1),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfffbf2e5),
      surfaceContainer: Color(0xfff6eddf),
      surfaceContainerHigh: Color(0xfff0e7d9),
      surfaceContainerHighest: Color(0xffeae1d4),
    );
  }

  ThemeData light() {
    return theme(lightScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffe4c36c),
      surfaceTint: Color(0xffe4c36c),
      onPrimary: Color(0xff3d2e00),
      primaryContainer: Color(0xff584400),
      onPrimaryContainer: Color(0xffffdf90),
      secondary: Color(0xFF6540D4),
      onSecondary: Color(0xFF46464A),
      secondaryContainer: Color(0xff51462a),
      onSecondaryContainer: Color(0xfff2e1bb),
      tertiary: Color(0xffaecfad),
      onTertiary: Color(0xff1a361e),
      tertiaryContainer: Color(0xff304d33),
      onTertiaryContainer: Color(0xffc9ecc8),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      surface: Color(0xff16130b),
      onSurface: Color(0xffeae1d4),
      onSurfaceVariant: Color(0xffcfc5b4),
      outline: Color(0xff989080),
      outlineVariant: Color(0xff4c4639),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffeae1d4),
      inversePrimary: Color(0xff745b0c),
      primaryFixed: Color(0xffffdf90),
      onPrimaryFixed: Color(0xff241a00),
      primaryFixedDim: Color(0xffe4c36c),
      onPrimaryFixedVariant: Color(0xff584400),
      secondaryFixed: Color(0xfff2e1bb),
      onSecondaryFixed: Color(0xff231b04),
      secondaryFixedDim: Color(0xffd5c5a0),
      onSecondaryFixedVariant: Color(0xff51462a),
      tertiaryFixed: Color(0xffc9ecc8),
      onTertiaryFixed: Color(0xff04210b),
      tertiaryFixedDim: Color(0xffaecfad),
      onTertiaryFixedVariant: Color(0xff304d33),
      surfaceDim: Color(0xff16130b),
      surfaceBright: Color(0xff3d392f),
      surfaceContainerLowest: Color(0xff110e07),
      surfaceContainerLow: Color(0xff1f1b13),
      surfaceContainer: Color(0xff231f17),
      surfaceContainerHigh: Color(0xff2e2a21),
      surfaceContainerHighest: Color(0xff39342b),
    );
  }

  ThemeData dark() {
    return theme(darkScheme());
  }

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
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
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
        foregroundColor: colorScheme.secondary,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        side: BorderSide(color: colorScheme.secondary),
        textStyle: textTheme.bodyLarge,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.secondary,
        textStyle: textTheme.bodyLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerLow,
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
        borderSide: BorderSide(color: AppColors.grey400.withValues(alpha: 0.3)),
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
      labelStyle: TextStyle(color: colorScheme.outline),
      hintStyle: TextStyle(color: colorScheme.outline.withValues(alpha: 0.7)),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: AppColors.grey100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.grey200,
      thickness: 1,
      space: AppSpacing.lg,
    ),
    tabBarTheme: TabBarThemeData(labelColor: colorScheme.secondary),
  );
}
