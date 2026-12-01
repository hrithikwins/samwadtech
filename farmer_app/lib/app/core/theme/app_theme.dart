import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_tokens.dart';
import 'dharma_typography.dart';
export 'dharma_typography.dart';

/// Static typography tokens aligned strictly with the 8-tier scale and DharmaTypography engine.
///
/// Delegates all typography styles to [DharmaTypography], ensuring universal
/// [DharmaTypography.isTestMode] protection and locale awareness across the app.
class AppTypography {
  AppTypography._();

  // ── Almendra / Tiro Devanagari Hindi: Headings ────────
  static TextStyle get hero => DharmaTypography.hero();
  static TextStyle get h1 => DharmaTypography.h1();
  static TextStyle get h2 => DharmaTypography.h2();
  static TextStyle get h3 => DharmaTypography.h3();
  static TextStyle get title => DharmaTypography.title();

  // ── Inter / Kalam: Body & UI ───────────────────────────
  static TextStyle get body => DharmaTypography.body();
  static TextStyle get small => DharmaTypography.small();

  /// Backwards-compatible alias for bodySmall (14pt Inter)
  static TextStyle get bodySmall => DharmaTypography.bodySmall();

  static TextStyle get caption => DharmaTypography.caption();

  static TextStyle get overline => DharmaTypography.bodyStyle(
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    color: AppColors.textTertiary,
  );

  // ── Courier Prime / Baloo 2: Data / Technical Folios ───
  static TextStyle get data => DharmaTypography.mono(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.governmentBlue,
        onPrimary: AppColors.pureWhite,
        primaryContainer: AppColors.blueLight,
        secondary: AppColors.templeGold,
        onSecondary: AppColors.pureWhite,
        secondaryContainer: AppColors.goldLight,
        surface: AppColors.pureWhite,
        onSurface: AppColors.textSecondary,
        surfaceContainerHighest: AppColors.border,
        error: AppColors.error,
        onError: AppColors.pureWhite,
      ),
      scaffoldBackgroundColor: AppColors.cream,

      // ── AppBar ──────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.governmentBlue,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: DharmaTypography.heading(
          color: AppColors.governmentBlue,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),

      // ── Card ────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: AppColors.pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(
            color: AppColors.border.withValues(alpha: AppOpacity.border),
          ),
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.paddingPage,
          vertical: AppSpacing.gapCard,
        ),
      ),

      // ── Elevated Button ────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.governmentBlue,
          foregroundColor: AppColors.pureWhite,
          elevation: 0,
          minimumSize: const Size(double.infinity, 56),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: DharmaTypography.bodyStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      // ── Outlined Button ─────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.governmentBlue,
          backgroundColor: AppColors.pureWhite,
          elevation: 0,
          minimumSize: const Size(double.infinity, 56),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.md,
          ),
          side: BorderSide(
            color: AppColors.governmentBlue.withValues(alpha: AppOpacity.border),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: DharmaTypography.bodyStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      // ── Text Button ─────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.governmentBlue,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          minimumSize: const Size(48, 48),
          textStyle: DharmaTypography.bodyStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      // ── Input / Text Field ──────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.searchBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(
            color: AppColors.border.withValues(alpha: AppOpacity.border),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(
            color: AppColors.border.withValues(alpha: AppOpacity.border),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.governmentBlue),
        ),
        hintStyle: DharmaTypography.body(
          fontSize: 16,
          color: AppColors.textTertiary,
        ),
        labelStyle: DharmaTypography.small(
          fontSize: 14,
          color: AppColors.textTertiary,
        ),
      ),

      // ── Chip ────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.searchBg,
        selectedColor: AppColors.governmentBlue,
        labelStyle: DharmaTypography.bodyStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: DharmaTypography.bodyStyle(
          color: AppColors.pureWhite,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          side: BorderSide(
            color: AppColors.border.withValues(alpha: AppOpacity.border),
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.paddingChipH,
          vertical: AppSpacing.paddingChipV,
        ),
      ),

      // ── Bottom Navigation ───────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.pureWhite,
        selectedItemColor: AppColors.governmentBlue,
        unselectedItemColor: AppColors.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),

      // ── Divider ─────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: AppColors.border.withValues(alpha: AppOpacity.divider),
        thickness: 1,
        space: AppSpacing.xl,
      ),

      // ── Snackbar ───────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.governmentBlue.withValues(alpha: 0.9),
        contentTextStyle: DharmaTypography.small(
          color: AppColors.pureWhite,
          fontSize: 14,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      // ── Dialog ──────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.bottomSheet),
        ),
      ),

      // ── Bottom Sheet ────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.bottomSheet),
          ),
        ),
      ),

      // ── Progress Indicator ──────────────────────────────
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.governmentBlue,
        linearTrackColor: AppColors.blueLight,
      ),

      // ── Typography ──────────────────────────────────────
      textTheme: TextTheme(
        displayLarge: AppTypography.hero,
        headlineLarge: AppTypography.h1,
        headlineMedium: AppTypography.h2,
        headlineSmall: AppTypography.h3,
        titleLarge: AppTypography.title,
        titleMedium: AppTypography.title,
        bodyLarge: AppTypography.body,
        bodyMedium: AppTypography.small,
        bodySmall: AppTypography.caption,
        labelLarge: AppTypography.small,
        labelMedium: AppTypography.caption,
        labelSmall: AppTypography.overline,
      ),
    );
  }

  static CupertinoThemeData get cupertino {
    return CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.governmentBlue,
      primaryContrastingColor: AppColors.pureWhite,
      barBackgroundColor: AppColors.pureWhite,
      scaffoldBackgroundColor: AppColors.pureWhite,
      textTheme: CupertinoTextThemeData(
        primaryColor: AppColors.governmentBlue,
        textStyle: AppTypography.body,
        navActionTextStyle: DharmaTypography.bodyStyle(
          color: AppColors.governmentBlue,
          fontSize: 17,
          fontWeight: FontWeight.w500,
        ),
        navTitleTextStyle: AppTypography.title,
        navLargeTitleTextStyle: AppTypography.h2,
        pickerTextStyle: AppTypography.body.copyWith(fontSize: 21),
        dateTimePickerTextStyle: AppTypography.body.copyWith(fontSize: 21),
      ),
    );
  }

  static TextStyle get headlineStyle => AppTypography.h1;
  static TextStyle get subheadingStyle => AppTypography.title;
  static TextStyle get bodyStyle => AppTypography.body;
  static TextStyle get captionStyle => AppTypography.caption;
  static TextStyle get labelStyle => AppTypography.small;
  static TextStyle get dataStyle => AppTypography.data;
  static TextStyle get goldLabelStyle => AppTypography.caption.copyWith(
    color: AppColors.templeGold,
    letterSpacing: 2,
    fontWeight: FontWeight.w600,
  );
}
