import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Unified mobile haptic feedback utility for Dharma Kendra Flutter app.
/// Wraps `HapticFeedback` safely (never throws in unit/widget tests or desktop)
/// and tracks telemetry counters for deterministic verification.
class HapticsService {
  static bool enabled = true;
  static int triggerCount = 0;
  static String lastProfile = '';

  @visibleForTesting
  static void resetTelemetry() {
    triggerCount = 0;
    lastProfile = '';
  }

  static Future<void> _trigger(String profile, Future<void> Function() action) async {
    if (!enabled) return;
    lastProfile = profile;
    triggerCount += 1;
    try {
      await action();
    } catch (_) {
      // Gracefully ignore missing platform channel implementations in unit/headless tests
    }
  }

  static Future<void> selection() => _trigger('selection', HapticFeedback.selectionClick);

  static Future<void> light() => _trigger('light', HapticFeedback.lightImpact);

  static Future<void> medium() => _trigger('medium', HapticFeedback.mediumImpact);

  static Future<void> heavy() => _trigger('heavy', HapticFeedback.heavyImpact);

  static Future<void> celebration() => _trigger('celebration', HapticFeedback.heavyImpact);
}
