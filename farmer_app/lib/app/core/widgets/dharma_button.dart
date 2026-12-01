import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/dharma_typography.dart';
import '../utils/haptics_service.dart';

enum DharmaButtonState { idle, loading, success, error }

class DharmaButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;
  final IconData? icon;
  final double height;
  final double borderRadius;
  final DharmaButtonState state;
  final bool isLoading;
  final bool isSuccess;
  final bool isError;
  final bool showProgressBelow;
  final bool autoTitleCase;

  const DharmaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isPrimary = true,
    this.icon,
    this.height = 56,
    this.borderRadius = AppRadius.button,
    this.state = DharmaButtonState.idle,
    this.isLoading = false,
    this.isSuccess = false,
    this.isError = false,
    this.showProgressBelow = false,
    this.autoTitleCase = true,
  });

  @override
  State<DharmaButton> createState() => _DharmaButtonState();
}

class _DharmaButtonState extends State<DharmaButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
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
    final displayLabel = widget.autoTitleCase
        ? DharmaTypography.toTitleCase(widget.label)
        : widget.label;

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

    // Resolve colors based on state (exhaustive enum matching, no unreachable default)
    Color getBgColor() {
      switch (actualState) {
        case DharmaButtonState.success:
          return AppColors.success;
        case DharmaButtonState.error:
          return AppColors.error;
        case DharmaButtonState.loading:
        case DharmaButtonState.idle:
          return widget.isPrimary ? AppColors.governmentBlue : AppColors.white;
      }
    }

    Color getFgColor() {
      switch (actualState) {
        case DharmaButtonState.success:
        case DharmaButtonState.error:
          return AppColors.white;
        case DharmaButtonState.loading:
        case DharmaButtonState.idle:
          return widget.isPrimary ? AppColors.white : AppColors.governmentBlue;
      }
    }

    final style = ElevatedButton.styleFrom(
      backgroundColor: getBgColor(),
      foregroundColor: getFgColor(),
      disabledBackgroundColor: getBgColor().withValues(alpha: actualState == DharmaButtonState.loading ? 0.8 : 0.6),
      disabledForegroundColor: getFgColor().withValues(alpha: 0.8),
      elevation: 0,
      minimumSize: Size(double.infinity, widget.height),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        side: widget.isPrimary
            ? BorderSide.none
            : BorderSide(color: getFgColor().withValues(alpha: 0.2)),
      ),
      textStyle: DharmaTypography.bodyMedium(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        text: displayLabel,
      ),
    );

    Widget buildContent() {
      if (actualState == DharmaButtonState.loading) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(getFgColor()),
              ),
            ),
            const SizedBox(width: 12),
            Text(displayLabel),
          ],
        );
      }

      if (actualState == DharmaButtonState.success) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, size: 20),
            const SizedBox(width: 8),
            Text(displayLabel),
          ],
        );
      }

      if (actualState == DharmaButtonState.error) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 20),
            const SizedBox(width: 8),
            Text(displayLabel),
          ],
        );
      }

      if (widget.icon != null) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, size: 20),
            const SizedBox(width: 8),
            Text(displayLabel),
          ],
        );
      }

      return Text(displayLabel);
    }

    final button = Listener(
      onPointerDown: (_) => isInteractive ? _controller.forward() : null,
      onPointerUp: (_) => _controller.reverse(),
      onPointerCancel: (_) => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: ElevatedButton(
          onPressed: isInteractive
              ? () {
                  HapticsService.light();
                  widget.onPressed();
                }
              : null,
          style: style,
          child: buildContent(),
        ),
      ),
    );

    if (widget.showProgressBelow && actualState == DharmaButtonState.loading) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          button,
          const SizedBox(height: 8),
          const ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            child: LinearProgressIndicator(
              minHeight: 4,
              backgroundColor: AppColors.blueLight,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.governmentBlue),
            ),
          ),
        ],
      );
    }

    return button;
  }
}
