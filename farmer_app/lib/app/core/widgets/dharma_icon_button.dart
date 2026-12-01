import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'dharma_button.dart';

class DharmaIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final DharmaButtonState state;
  final bool isLoading;
  final bool isSuccess;
  final bool isError;
  final double size;
  final Color? color;
  final String? tooltip;
  final double minTouchTarget;

  const DharmaIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.state = DharmaButtonState.idle,
    this.isLoading = false,
    this.isSuccess = false,
    this.isError = false,
    this.size = 24.0,
    this.color,
    this.tooltip,
    this.minTouchTarget = AppSpacing.touchPreferred,
  });

  @override
  State<DharmaIconButton> createState() => _DharmaIconButtonState();
}

class _DharmaIconButtonState extends State<DharmaIconButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    // Tactile scale down to 0.96 in 120ms with Curves.easeOut
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    DharmaButtonState actualState = widget.state;
    if (actualState == DharmaButtonState.idle) {
      if (widget.isLoading) {
        actualState = DharmaButtonState.loading;
      } else if (widget.isSuccess) {
        actualState = DharmaButtonState.success;
      } else if (widget.isError) {
        actualState = DharmaButtonState.error;
      }
    }

    final isInteractive = actualState == DharmaButtonState.idle;

    Widget buildIcon() {
      switch (actualState) {
        case DharmaButtonState.loading:
          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.color ?? AppColors.governmentBlue,
              ),
            ),
          );
        case DharmaButtonState.success:
          return Icon(
            Icons.check_circle_outline,
            size: widget.size,
            color: AppColors.success,
          );
        case DharmaButtonState.error:
          return Icon(
            Icons.error_outline,
            size: widget.size,
            color: AppColors.error,
          );
        case DharmaButtonState.idle:
          return Icon(
            widget.icon,
            size: widget.size,
            color: isInteractive
                ? (widget.color ?? AppColors.governmentBlue)
                : (widget.color ?? AppColors.governmentBlue).withValues(alpha: 0.5),
          );
      }
    }

    // Enforce minimum 48dp (preferred 56dp) touch target bounding box
    final double effectiveTarget = widget.minTouchTarget.clamp(AppSpacing.touchMin, double.infinity);

    return Listener(
      onPointerDown: (_) => isInteractive ? _controller.forward() : null,
      onPointerUp: (_) => _controller.reverse(),
      onPointerCancel: (_) => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: IconButton(
          icon: buildIcon(),
          constraints: BoxConstraints(
            minWidth: effectiveTarget,
            minHeight: effectiveTarget,
          ),
          padding: EdgeInsets.all(
            ((effectiveTarget - widget.size) / 2).clamp(0.0, double.infinity),
          ),
          onPressed: isInteractive ? widget.onPressed : null,
          tooltip: widget.tooltip,
        ),
      ),
    );
  }
}
