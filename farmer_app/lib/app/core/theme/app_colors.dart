import 'package:flutter/material.dart';

/// Centralized Color Tokens for Dharma Kendra.
///
/// Strictly conforms to `docs/08-ui-system/design_system.md` v4.0:
/// - Rule 1: White is the canvas (#FFFFFF everywhere).
/// - Rule 2: Government Blue is the voice (#1D0A69 for titles, navigation, buttons, icons).
/// - Heritage Rule: Temple Gold (#D4AF37) is restricted to earned moments (<= 5% interface).
class AppColors {
  AppColors._();

  // ── Daylight Pearl Soil Canvas & Pure Card White ────────────────
  /// Primary canvas background token: Daylight pearl soil tone (#FBF7F6).
  static const Color cream = Color(0xFFFBF7F6);

  /// Warm daylight paper tone (#FBF7F6).
  static const Color warmWhite = Color(0xFFFBF7F6);

  /// Normal dawn horizon paper tone (#FDFBF7).
  static const Color dawnPaper = Color(0xFFFDFBF7);

  /// Pure card & dialog surface white (#FFFFFF).
  static const Color pureWhite = Color(0xFFFFFFFF);

  /// Standard white alias.
  static const Color white = pureWhite;

  // ── Primary: Grounded Teal Authority Voice ─────────────
  /// Grounded Teal voice (#1F4E5B) for regional development and institutional authority.
  static const Color governmentBlue = Color(0xFF1F4E5B);
  static const Color primaryTeal = Color(0xFF1F4E5B);
  static const Color rainCloudBlue = governmentBlue;

  /// Grounded teal light variant (#2F6F7F).
  static const Color rainCloudBlueLight = Color(0xFF2F6F7F);

  /// Grounded teal dark variant (#153740).
  static const Color rainCloudBlueDark = Color(0xFF153740);

  /// Darkest ink blue (#060D19) for nocturnal & meditative backdrops.
  static const Color darkestInkBlue = Color(0xFF060D19);

  /// Solemn silence void (#000000).
  static const Color pitchBlack = Color(0xFF000000);

  /// Soft tint (#F0F0F5) for active tabs and containers.
  static const Color blueLight = Color(0xFFF0F0F5);

  /// Subtle border tint (#E8E2D9).
  static const Color blueBorder = Color(0xFFE8E2D9);

  /// Daylight paper surface tint (#FAF9F7).
  static const Color blueSurface = cream;

  // ── Sacred Illumination: Temple Gold / Pitambar Mustard ────
  /// Temple Gold (#D4AF37) for sacred illumination, active progress, and earned moments.
  static const Color templeGold = Color(0xFFD4AF37);

  /// Pitambar Mustard (#C98717).
  static const Color pitambarMustard = Color(0xFFC98717);
  static const Color primaryOrange = pitambarMustard;
  static const Color pitambarMustardLight = Color(0xFFE2A42F);
  static const Color pitambarMustardDark = Color(0xFF9E6409);
  static const Color primaryRed = Color(0xFFC62828);

  /// Soft gold highlight (#FCF8E8) for earned card backdrops.
  static const Color goldLight = Color(0xFFFCF8E8);

  // ── Heritage Accents ───────────────────────────────────────
  /// Heritage Brown (#6B4423) for warm stone and wood accents.
  static const Color heritageBrown = Color(0xFF6B4423);

  /// Soft brown highlight (#F5F0EB).
  static const Color brownLight = Color(0xFFF5F0EB);

  /// Accent brown tint (#8B6F47).
  static const Color heritageBrownLight = Color(0xFF8B6F47);

  // ── Functional & Status Colors ──────────────────────────────
  /// Liberty green (#198754).
  static const Color success = Color(0xFF198754);
  static const Color libertyGreen = success;

  /// Warning gold (#D4AF37).
  static const Color warning = templeGold;

  /// Error red (#C62828 / #DC3545).
  static const Color error = Color(0xFFC62828);

  /// Information blue (#525266). Aligned to Government Blue.
  static const Color info = governmentBlue;

  // ── Neutral Grayscale & Typography ─────────────────────────
  static const Color charcoal = Color(0xFF2C3E50);
  static const Color stone = Color(0xFF1C1917);
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF525266);
  static const Color textTertiary = Color(0xFF7A7A8C);
  static const Color textMuted = Color(0xFF7A7A8C);
  static const Color textDisabled = Color(0xFFB0B0C0);
  static const Color border = Color(0xFFE8E2D9);
  static const Color borderLight = Color(0xFFE8E2D9);
  static const Color accentOchre = pitambarMustard;
  static const Color surfaceLight = Color(0xFFFAF9F7);
  static const Color searchBg = Color(0xFFF5F3EF);

  // ── Semantic Token Mappings ────────────────────────────────
  static const Color primary700 = governmentBlue;
  static const Color primary100 = blueLight;
  static const Color gold500 = templeGold;
  static const Color gold100 = goldLight;
  static const Color neutral0 = pureWhite;
  static const Color neutral50 = surfaceLight;
  static const Color neutral100 = warmWhite;
  static const Color neutral200 = border;
  static const Color neutral300 = Color(0xFFD1D5DB);
  static const Color neutral400 = Color(0xFFB0B0C0);
  static const Color neutral500 = textDisabled;
  static const Color neutral600 = textTertiary;
  static const Color neutral700 = governmentBlue;
  static const Color neutral800 = charcoal;
  static const Color neutral900 = darkestInkBlue;

  static const Color backgroundDark = darkestInkBlue;

  /// Helper for backwards-compatible opacity adjustments without deprecation warnings.
  static Color withOpacity(Color c, double op) => c.withValues(alpha: op);
}
