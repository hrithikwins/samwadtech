import 'package:flutter/cupertino.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';

class VolunteerEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String ctaLabel;
  final VoidCallback onCtaPressed;
  final IconData icon;

  const VolunteerEmptyState({
    super.key,
    required this.title,
    required this.message,
    required this.ctaLabel,
    required this.onCtaPressed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.heritageBrownLight.withOpacity(0.3)),
          const SizedBox(height: 24),
          Text(title, style: AppTheme.headlineStyle.copyWith(fontSize: 18)),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTheme.labelStyle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          CupertinoButton(
            color: AppColors.governmentBlue,
            onPressed: onCtaPressed,
            child: Text(ctaLabel),
          ),
        ],
      ),
    );
  }
}
