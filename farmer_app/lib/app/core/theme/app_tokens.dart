import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;
  static const double massive = 64;
  static const double section = 80;
  static const double page = 96;

  static const double horizontalPadding = lg;
  static const double cardGap = md;
  static const double sectionGap = xl;
  static const double pageGap = xxl;
  static const double touchMin = 48;
  static const double touchPreferred = 56;

  // Card padding updated from md (16) to lg (20) per design_system.md:209
  static const double paddingCard = lg;
  static const double paddingSection = xxl;
  static const double paddingPage = lg;
  static const double paddingChipH = xs;
  static const double paddingChipV = 6;
  static const double gapChip = xs;
  static const double gapCard = sm;
  static const double gapSection = xl;
  static const double gapList = sm;
}

class AppRadius {
  const AppRadius._();

  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 28;
  static const double xxxxl = 32;
  static const double full = 9999;

  static const double card = xxl;
  static const double button = 18;
  static const double chip = 18;
  static const double searchBar = 18;
  static const double bottomSheet = xxxxl;
  static const double bottomNav = xxxl;
  static const double input = md;
  static const double badge = 12;
  static const double container = lg;
  static const double tile = md;
}

class AppElevation {
  const AppElevation._();

  static final List<BoxShadow> level0 = [];

  static final List<BoxShadow> level1 = [
    BoxShadow(
      color: AppColors.heritageBrown.withValues(alpha: 0.04),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static final List<BoxShadow> level2 = [
    BoxShadow(
      color: AppColors.heritageBrown.withValues(alpha: 0.06),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> level3 = [
    BoxShadow(
      color: AppColors.heritageBrown.withValues(alpha: 0.08),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  static final List<BoxShadow> level4 = [
    BoxShadow(
      color: AppColors.heritageBrown.withValues(alpha: 0.10),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  // Card elevation default is 0 (no shadows) per design_system.md:211
  static List<BoxShadow> get card => level0;
  static List<BoxShadow> get cardHover => level0;
  static List<BoxShadow> get modal => level4;
  static List<BoxShadow> get button => level0;
}

class AppOpacity {
  const AppOpacity._();

  static const double disabled = 0.38;
  static const double hint = 0.50;
  static const double divider = 0.12;
  static const double border = 0.20;
  static const double surface = 0.08;
  static const double hover = 0.05;
}

class AppTokens {
  const AppTokens._();

  static const double comfortableTouchTarget = AppSpacing.touchPreferred;
  static const double minTouchTarget = AppSpacing.touchMin;
  static const double radiusButton = AppRadius.button;
  static const double radiusCard = AppRadius.card;
  static const double radiusItem = 14;
  static const double radiusSearchBar = AppRadius.searchBar;
  static const double radiusBottomSheet = AppRadius.bottomSheet;
  static const double radiusNavBar = AppRadius.bottomNav;
  static const double radiusChip = AppRadius.chip;
  static const double paddingHorizontal = AppSpacing.horizontalPadding;
  static const double paddingCard = AppSpacing.paddingCard;
  static const double gapCard = AppSpacing.cardGap;
  static const double gapSection = AppSpacing.sectionGap;
  static const double gapPage = AppSpacing.pageGap;
}

