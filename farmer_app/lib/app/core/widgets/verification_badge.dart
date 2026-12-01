import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../../domain/services/entities/provider_verification.dart';

class VerificationBadge extends StatelessWidget {
  final VerificationStatus type;

  const VerificationBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    switch (type) {
      case VerificationStatus.platformVerified:
        label = 'Platform';
        color = AppColors.governmentBlue;
      case VerificationStatus.communityVerified:
        label = 'Community';
        color = Colors.teal;
      case VerificationStatus.organizationVerified:
        label = 'Org';
        color = AppColors.heritageBrown;
      case VerificationStatus.expertVerified:
        label = 'Expert';
        color = Colors.purple;
      case VerificationStatus.officialVerified:
        label = 'Official';
        color = AppColors.libertyGreen;
      case VerificationStatus.pending:
        label = 'Pending';
        color = Colors.orange;
      case VerificationStatus.rejected:
        label = 'Rejected';
        color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.labelStyle.copyWith(fontSize: 10, color: color),
          ),
        ],
      ),
    );
  }
}
