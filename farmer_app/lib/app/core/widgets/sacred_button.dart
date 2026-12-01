import 'package:flutter/material.dart';
import 'dharma_button.dart';

/// Legacy button widget from initial prototype.
///
/// **DEPRECATED**: Use [DharmaButton] directly.
/// [DharmaButton] complies with `docs/08-ui-system/design_system.md`:
/// - Full-width 56dp comfortable touch target
/// - Tactile scale-down animation (0.96 scale in 120ms with Curves.easeOut on touch)
/// - Pure White / Government Blue official tokens
/// - 18px standard button border radius
@Deprecated('Use DharmaButton instead')
class SacredButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;

  const SacredButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    return DharmaButton(
      label: text,
      onPressed: onPressed,
      isPrimary: isPrimary,
    );
  }
}
