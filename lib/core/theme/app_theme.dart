import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Material 3 themes for Moodly — "Serene Nature" design system.
///
/// The design system favors rounded shapes, generous spacing, subtle borders
/// and soft shadows to keep the app calm and premium. All colors come from
/// [AppColors] so the design system stays consistent across screens and both
/// themes.
///
/// Typography:
///   - Headings: Manrope (falls back to system font)
///   - Body: Inter (falls back to system font)
abstract final class AppTheme {
  /// Font family used for headings (titles, labels, greetings).
  static const String _headingFont = 'Inter';

  /// Font family used for body text.
  static const String _bodyFont = 'Inter';

  /// Corner radius applied to every card across the app.
  static const double cardRadius = 24;

  /// Corner radius applied to smaller components (chips, buttons, inputs).
  static const double componentRadius = 16;

  static ThemeData light() => _base(
    brightness: Brightness.light,
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceTint: AppColors.lightSurfaceTint,
    onSurface: AppColors.lightPrimaryText,
    secondaryOnSurface: AppColors.lightSecondaryText,
    cardBorder: AppColors.lightCardBorder,
    brandPrimary: AppColors.primary,
    brandSecondary: AppColors.secondary,
    brandAccent: AppColors.accent,
    brandDarkForest: AppColors.darkForest,
  );

  static ThemeData dark() => _base(
    brightness: Brightness.dark,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceTint: AppColors.darkSurfaceTint,
    onSurface: AppColors.darkPrimaryText,
    secondaryOnSurface: AppColors.darkSecondaryText,
    cardBorder: AppColors.darkCardBorder,
    brandPrimary: AppColors.darkPrimary,
    brandSecondary: AppColors.darkSecondary,
    brandAccent: AppColors.darkAccent,
    brandDarkForest: AppColors.darkPrimary,
  );

  static ThemeData _base({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceTint,
    required Color onSurface,
    required Color secondaryOnSurface,
    required Color cardBorder,
    required Color brandPrimary,
    required Color brandSecondary,
    required Color brandAccent,
    required Color brandDarkForest,
  }) {
    final bool isLight = brightness == Brightness.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: brandPrimary,
      onPrimary: Colors.white,
      primaryContainer: isLight ? AppColors.lightSurfaceTint : brandPrimary,
      onPrimaryContainer: isLight ? brandPrimary : Colors.white,
      secondary: brandSecondary,
      onSecondary: isLight ? brandDarkForest : brandPrimary,
      secondaryContainer: brandSecondary,
      onSecondaryContainer: brandDarkForest,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceTint,
      error: AppColors.danger,
      onError: Colors.white,
      outline: cardBorder,
      outlineVariant: cardBorder,
      surfaceContainer: surface,
    );

    final textTheme = TextTheme(
      headlineLarge: TextStyle(
        fontFamily: _headingFont,
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: onSurface,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontFamily: _headingFont,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: onSurface,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontFamily: _headingFont,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: _headingFont,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: _bodyFont,
        fontSize: 16,
        height: 1.7,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: _bodyFont,
        fontSize: 15,
        height: 1.6,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: _bodyFont,
        fontSize: 13,
        height: 1.5,
        color: secondaryOnSurface,
      ),
      labelLarge: TextStyle(
        fontFamily: _bodyFont,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontFamily: _bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryOnSurface,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: _bodyFont,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: cardBorder, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(color: cardBorder, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? const Color(0xFFFAF7EF) : const Color(0xFF2A392E),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        hintStyle: TextStyle(
          fontFamily: _bodyFont,
          color: secondaryOnSurface,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(componentRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(componentRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(componentRadius),
          borderSide: BorderSide(color: brandPrimary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(componentRadius),
          borderSide: BorderSide(color: AppColors.danger, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(componentRadius),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: brandPrimary,
          minimumSize: const Size(64, 52),
          side: BorderSide(color: brandPrimary, width: 1.5),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(componentRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: onSurface,
        contentTextStyle: TextStyle(
          fontFamily: _bodyFont,
          color: surface,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: brandPrimary.withValues(alpha: 0.12),
        height: 80,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? brandPrimary
                : secondaryOnSurface,
            size: 26,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: _bodyFont,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? brandPrimary
                : secondaryOnSurface,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.comfortable,
          textStyle: WidgetStatePropertyAll(
            TextStyle(
              fontFamily: _bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: onSurface,
            ),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : onSurface,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? brandPrimary : surface,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: cardBorder)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: brandPrimary.withValues(alpha: 0.12),
        side: BorderSide(color: cardBorder),
        labelStyle: TextStyle(
          fontFamily: _bodyFont,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: brandPrimary),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: brandPrimary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        iconColor: secondaryOnSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
    );
  }

  /// Soft elevation shadow used by cards.
  static BoxShadow cardShadow({required bool isLight}) {
    return BoxShadow(
      color: Colors.black.withValues(alpha: isLight ? 0.06 : 0.25),
      blurRadius: 20,
      offset: const Offset(0, 8),
    );
  }

  /// Soft nature-inspired shadow with a subtle green tint.
  static BoxShadow natureShadow({required bool isLight}) {
    return BoxShadow(
      color: brandDarkForestColor(isLight)
          .withValues(alpha: isLight ? 0.08 : 0.30),
      blurRadius: 24,
      offset: const Offset(0, 10),
    );
  }

  static Color brandDarkForestColor(bool isLight) =>
      isLight ? AppColors.darkForest : AppColors.darkPrimary;
}
