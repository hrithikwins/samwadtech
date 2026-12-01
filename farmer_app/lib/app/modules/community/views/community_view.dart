import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_app_bar.dart';
import 'package:dharma_kendra/app/core/widgets/skeleton_widgets.dart';
import 'package:dharma_kendra/app/modules/community/controllers/community_controller.dart';
import 'package:dharma_kendra/app/modules/community/views/satsang_list_view.dart';
import 'package:dharma_kendra/app/routes/app_pages.dart';

class CommunityView extends GetView<CommunityController> {
  const CommunityView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DharmaAppBar(title: 'community'.tr),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'sacred_participation'.tr,
              style: AppTheme.headlineStyle.copyWith(fontSize: 32),
            ),
            const SizedBox(height: 16),
            Text(
              'Connect for live discussions, seva updates, and study circles.',
              style: AppTheme.bodyStyle,
            ),
            const SizedBox(height: 48),
            _buildCommunityCard(
              'yatra_circles'.tr,
              'yatra_desc'.tr,
              CupertinoIcons.group,
              onTap: () {},
            ),
            const SizedBox(height: 32),
            _buildCommunityCard(
              'volunteer_pool'.tr,
              'vol_desc'.tr,
              CupertinoIcons.hand_raised,
              onTap: () => Get.toNamed(Routes.VOLUNTEER_POOL),
            ),
            const SizedBox(height: 32),
            _buildCommunityCard(
              'Satsang & Teachings',
              'Join daily discourses by traditional scholars.',
              CupertinoIcons.book,
              onTap: () => Get.to(() => const SatsangListView()),
            ),
            const SizedBox(height: 48),
            _buildCirclesListSimple(),
          ],
        ),
      ),
    );
  }


  Widget _buildCommunityCard(
    String title,
    String subtitle,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.heritageBrownLight.withOpacity(0.1),
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.templeGold, size: 24),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.headlineStyle.copyWith(fontSize: 20)),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTheme.bodyStyle.copyWith(
                      fontSize: 14,
                      color: AppColors.heritageBrownLight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildCirclesListSimple() {
    return Obx(() {
      if (controller.isLoading.value) {
        return ListView.builder(
          itemCount: 4,
          itemBuilder: (_, __) => const SkeletonListTile(),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YATRA CIRCLES',
            style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12),
          ),
          const SizedBox(height: 24),
          ...controller.yatraCircles.map((circle) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: GestureDetector(
                onTap: () => controller.joinCircle(circle),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      circle,
                      style: AppTheme.headlineStyle.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A shared circle for pilgrimage, seva, and community care.',
                      style: AppTheme.bodyStyle.copyWith(fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      );
    });
  }
}
