import 'package:flutter/material.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/data/models/charcha_community_model.dart';

class CommunityRulesDialog extends StatelessWidget {
  final CharchaCommunityModel community;
  final VoidCallback onAgree;

  const CommunityRulesDialog({
    super.key,
    required this.community,
    required this.onAgree,
  });

  static Future<bool?> show(BuildContext context, CharchaCommunityModel community) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CommunityRulesDialog(
        community: community,
        onAgree: () {
          Navigator.of(ctx).pop(true);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutral300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: AppColors.primaryOrange,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to ${community.name}',
                      style: DharmaTypography.title(
                        fontWeight: FontWeight.w700,
                        color: AppColors.governmentBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Community Rules & Verification Guidelines',
                      style: DharmaTypography.caption(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppColors.neutral200),
          const SizedBox(height: 16),
          _buildRuleItem(
            context,
            icon: Icons.favorite_border,
            title: '1. Dharmic & Respectful Speech',
            desc: 'Zero tolerance for abusive, derogatory, or disruptive language.',
          ),
          const SizedBox(height: 14),
          _buildRuleItem(
            context,
            icon: Icons.mic_none_outlined,
            title: '2. Voice Verification Gateway',
            desc: 'New members must join #verification-vc to introduce themselves to moderators.',
          ),
          const SizedBox(height: 14),
          _buildRuleItem(
            context,
            icon: Icons.block_outlined,
            title: '3. No Spam or Commercial Ads',
            desc: 'Keep conversations focused on knowledge, sadhana, and community fellowship.',
          ),
          const SizedBox(height: 14),
          _buildRuleItem(
            context,
            icon: Icons.verified_user_outlined,
            title: '4. Privacy & Mutual Consent',
            desc: 'Respect other devotees and maintain safety across all channels.',
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: onAgree,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'I Agree · Enter Verification VC',
                style: DharmaTypography.body(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildRuleItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.governmentBlue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: DharmaTypography.body(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.neutral900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: DharmaTypography.caption(
                  color: AppColors.neutral600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
