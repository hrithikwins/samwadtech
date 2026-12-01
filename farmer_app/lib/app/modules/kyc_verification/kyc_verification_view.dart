import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show CircleAvatar;
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';

class KYCVerificationView extends StatelessWidget {
  const KYCVerificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'kyc_verification'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  const Icon(
                    CupertinoIcons.shield,
                    color: AppColors.templeGold,
                    size: 64,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'identity_verification'.tr,
                    style: AppTheme.headlineStyle,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'kyc_desc'.tr,
                    style: AppTheme.bodyStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  _buildKYCStep('1', 'Upload ID Proof', true),
                  _buildKYCStep('2', 'Traditional Certification', false),
                  _buildKYCStep('3', 'Background Check', false),
                  const SizedBox(height: 40),
                  CupertinoButton(
                    color: AppColors.governmentBlue,
                    onPressed: () {},
                    child: const Text(
                      'Start Verification',
                      style: TextStyle(color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKYCStep(String step, String title, bool isComplete) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isComplete ? AppColors.libertyGreen : AppColors.warmWhite,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                isComplete ? AppColors.libertyGreen : AppColors.warmWhite,
            radius: 12,
            child: Text(
              step,
              style: TextStyle(
                color: isComplete ? AppColors.white : AppColors.heritageBrown,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(title, style: AppTheme.bodyStyle),
          const Spacer(),
          if (isComplete)
            const Icon(
              CupertinoIcons.checkmark_circle_fill,
              color: AppColors.libertyGreen,
              size: 20,
            ),
        ],
      ),
    );
  }
}
