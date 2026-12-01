import 'package:flutter/material.dart';

class FadeInEntrance extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final double offset;

  const FadeInEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 0,
  });

  @override
  Widget build(BuildContext context) {
    // Simplified: No actual animation for radical minimalism unless strictly needed.
    // We keep the widget to avoid breaking many files, but remove the "cinematic" noise.
    return child;
  }
}
