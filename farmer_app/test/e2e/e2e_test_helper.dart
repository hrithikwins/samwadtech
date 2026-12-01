import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';


/// Test helper providing standard harnesses, configuration, and assertions
/// for the Dharma Kendra E2E test suite.
class E2ETestHelper {
  static void setupE2ETestEnvironment() {
    Get.testMode = true;
    GoogleFonts.config.allowRuntimeFetching = true;
    const MethodChannel pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      pathChannel,
      (MethodCall methodCall) async {
        return '.';
      },
    );

    // Filter out headless font fetch exceptions from failing widget tests
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      final errorStr = details.exception.toString();
      if (errorStr.contains('Failed to load font with url') ||
          errorStr.contains('google_fonts') ||
          errorStr.contains('fonts.gstatic.com')) {
        return;
      }
      originalOnError?.call(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      if (error.toString().contains('Failed to load font with url') ||
          error.toString().contains('google_fonts') ||
          error.toString().contains('fonts.gstatic.com')) {
        return true;
      }
      return false;
    };
  }

  static void resetE2ETestEnvironment() {
    Get.reset();
    for (final f in pendingFontFutures) {
      f.catchError((_) {});
    }
    pendingFontFutures.clear();
  }

  static void suppressFontErrors() {
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      final errorStr = details.exception.toString();
      if (errorStr.contains('Failed to load font') ||
          errorStr.contains('google_fonts') ||
          errorStr.contains('fonts.gstatic.com')) {
        return;
      }
      originalOnError?.call(details);
    };
  }

  /// Builds a GetMaterialApp wrapper configured with official design system tokens.
  static Widget buildTestApp({
    required Widget child,
    Locale locale = const Locale('en', 'US'),
    ThemeData? theme,
    double? textScaleFactor,
    Size screenSize = const Size(390, 844), // iPhone standard frame
  }) {
    final effectiveTheme = theme ??
        ThemeData.light().copyWith(
          scaffoldBackgroundColor: AppColors.white,
          primaryColor: AppColors.governmentBlue,
        );
    return MediaQuery(
      data: MediaQueryData(
        size: screenSize,
        textScaler: textScaleFactor != null
            ? TextScaler.linear(textScaleFactor)
            : const TextScaler.linear(1.0),
      ),
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: effectiveTheme,
        locale: locale,
        home: Material(
          type: MaterialType.transparency,
          child: child,
        ),
      ),
    );
  }

  /// Finds the RenderBox size of a target finder.
  static Size getWidgetSize(WidgetTester tester, Finder finder) {
    final RenderBox renderBox = tester.renderObject(finder);
    return renderBox.size;
  }

  /// Calculates relative luminance contrast ratio between two colors (WCAG 2.1 formula).
  static double calculateContrastRatio(Color c1, Color c2) {
    final double l1 = c1.computeLuminance();
    final double l2 = c2.computeLuminance();
    final double lighter = l1 > l2 ? l1 : l2;
    final double darker = l1 > l2 ? l2 : l1;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Simulates a press down on a widget to observe tactile scale reduction.
  static Future<TestGesture> pressDown(WidgetTester tester, Finder finder) async {
    final gesture = await tester.startGesture(tester.getCenter(finder));
    await tester.pump(const Duration(milliseconds: 120));
    return gesture;
  }

  /// Releases a pressed gesture.
  static Future<void> releasePress(WidgetTester tester, TestGesture gesture) async {
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 120));
  }
}
