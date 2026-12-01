import 'package:flutter/material.dart';

/// An inherited scope that coordinates nested skeleton widgets to share a single
/// shimmer animation instead of spawning redundant desynchronized tickers.
class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required super.child});

  @override
  bool updateShouldNotify(_ShimmerScope oldWidget) => false;
}

/// A shimmer loading animation that creates a smooth gradient sweep effect.
///
/// Complies with `docs/08-ui-system/design_system.md`:
/// - Shimmer sweep duration: 1500ms
/// - Pure White canvas palette: neutral cool gray base (`0xFFEEEEF2`) with pure white (`0xFFFFFFFF`) sweep
/// - Zero yellowish-cream tint
class ShimmerLoader extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color highlightColor;
  final Duration duration;

  const ShimmerLoader({
    super.key,
    required this.child,
    this.baseColor = const Color(0xFFEEEEF2),
    this.highlightColor = const Color(0xFFFFFFFF),
    this.duration = const Duration(milliseconds: 1500),
  });

  /// Check if the widget is already nested inside an active ShimmerLoader.
  static bool isInside(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShimmerScope>() != null;
  }

  /// Convenience wrapper to apply shimmer loader on any widget.
  static Widget wrap({
    required Widget child,
    Color? baseColor,
    Color? highlightColor,
    Duration? duration,
  }) {
    return ShimmerLoader(
      baseColor: baseColor ?? const Color(0xFFEEEEF2),
      highlightColor: highlightColor ?? const Color(0xFFFFFFFF),
      duration: duration ?? const Duration(milliseconds: 1500),
      child: child,
    );
  }

  @override
  State<ShimmerLoader> createState() => _ShimmerLoaderState();
}

class _ShimmerLoaderState extends State<ShimmerLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If already wrapped in an outer ShimmerLoader, pass through directly
    // to prevent conflicting shader masks and maintain synchronized animation.
    if (ShimmerLoader.isInside(context)) {
      return widget.child;
    }

    return _ShimmerScope(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.baseColor,
                  widget.highlightColor,
                  widget.baseColor,
                ],
                stops: [
                  (_controller.value - 0.3).clamp(0.0, 1.0),
                  _controller.value,
                  (_controller.value + 0.3).clamp(0.0, 1.0),
                ],
              ).createShader(bounds);
            },
            child: widget.child,
          );
        },
      ),
    );
  }
}
