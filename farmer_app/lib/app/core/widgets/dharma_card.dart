import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

class DharmaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final double? width;
  final BoxBorder? border;

  const DharmaCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.radius = AppRadius.card,
    this.onTap,
    this.onLongPress,
    this.color,
    this.width,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          width: width,
          margin: margin,
          padding: padding ?? const EdgeInsets.all(AppSpacing.paddingCard),
          decoration: BoxDecoration(
            color: color ?? AppColors.white,
            borderRadius: BorderRadius.circular(radius),
            border: border ?? Border.all(
              color: AppColors.border.withValues(alpha: 0.5),
              width: 1.0,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
