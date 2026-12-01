import 'package:flutter/cupertino.dart';
import 'dart:math' as math;

class TypographyUtils {
  static double responsiveFontSize(
    BuildContext context,
    double baseSize, {
    double min = 12,
    double max = 48,
  }) {
    double width = MediaQuery.of(context).size.width;
    // Simple clamp-like logic: (width / 100) * factor
    // For mobile, we usually have width between 320 and 480
    double scaled = baseSize * (width / 375); // 375 is standard iPhone width
    return math.max(min, math.min(max, scaled));
  }

  static double clamp(double value, double min, double max) {
    return math.max(min, math.min(max, value));
  }
}
