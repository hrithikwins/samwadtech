import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/dharma_typography.dart';
import 'dharma_button.dart';

/// Standardized Empty & Error State Component for Dharma Kendra.
///
/// Strictly conforms to `docs/08-ui-system/design_system.md`:
/// - Icon Container: 80x80dp with 24px radius (`AppRadius.card`), subtle border
/// - Icon: 36dp centered
/// - Title: 20pt (H3) w600 Government Blue (`#1D0A69`), `GoogleFonts.outfit`
/// - Description: 14pt (Small) w400 textTertiary, `GoogleFonts.inter` with 1.4 line height
/// - CTA: Full-width 56dp `DharmaButton` with tactile feedback
/// - Error Handling: Dedicated `.error` constructor for actionable network/query retries
class DharmaEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryButtonPressed;
  final Widget? customAction;
  final Widget? customIcon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final bool isError;

  const DharmaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.buttonLabel,
    this.onButtonPressed,
    this.secondaryButtonLabel,
    this.onSecondaryButtonPressed,
    this.customAction,
    this.customIcon,
    this.iconColor,
    this.iconBackgroundColor,
    this.isError = false,
  });

  /// Factory constructor for network errors, database exceptions, and retryable failures.
  factory DharmaEmptyState.error({
    Key? key,
    String? title,
    required String description,
    String? retryLabel,
    VoidCallback? onRetry,
    IconData icon = Icons.cloud_off_rounded,
    Widget? customAction,
  }) {
    return DharmaEmptyState(
      key: key,
      icon: icon,
      title: title ?? 'Unable to Load Data',
      description: description,
      buttonLabel: retryLabel ?? 'Try Again',
      onButtonPressed: onRetry,
      iconColor: AppColors.error,
      iconBackgroundColor: const Color(0xFFFDE8E8),
      isError: true,
      customAction: customAction,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor = iconColor ??
        (isError ? AppColors.error : AppColors.governmentBlue);

    final effectiveBgColor = iconBackgroundColor ??
        (isError
            ? const Color(0xFFFDE8E8)
            : AppColors.blueLight);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.horizontalPadding + 16,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 80x80 Container with 24px radius
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: effectiveBgColor,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(
                  color: isError
                      ? AppColors.error.withValues(alpha: 0.2)
                      : AppColors.border.withValues(alpha: 0.5),
                  width: 1.0,
                ),
              ),
              child: customIcon ??
                  Icon(
                    icon,
                    size: 36,
                    color: effectiveIconColor,
                  ),
            ),
            const SizedBox(height: 24),

            // 20pt Title (H3, w600, Government Blue / Error Red)
            Text(
              title,
              style: DharmaTypography.heading(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isError ? AppColors.error : AppColors.governmentBlue,
                height: 1.25,
                text: title,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // 14pt Description (Small, Inter, TextTertiary)
            Text(
              description,
              style: DharmaTypography.bodyStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.textTertiary,
                height: 1.4,
                text: description,
              ),
              textAlign: TextAlign.center,
            ),

            // Actionable CTA (DharmaButton)
            if (customAction != null) ...[
              const SizedBox(height: 24),
              customAction!,
            ] else if (buttonLabel != null && onButtonPressed != null) ...[
              const SizedBox(height: 24),
              DharmaButton(
                label: buttonLabel!,
                onPressed: onButtonPressed!,
                isPrimary: true,
              ),
            ],

            // Optional Secondary CTA
            if (secondaryButtonLabel != null && onSecondaryButtonPressed != null) ...[
              const SizedBox(height: 12),
              DharmaButton(
                label: secondaryButtonLabel!,
                onPressed: onSecondaryButtonPressed!,
                isPrimary: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
