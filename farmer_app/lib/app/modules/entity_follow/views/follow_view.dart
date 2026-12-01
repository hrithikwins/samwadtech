import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../controllers/follow_controller.dart';
import '../../auth/controllers/auth_controller.dart';

class FollowView extends GetView<FollowController> {
  const FollowView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'My Network'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CupertinoActivityIndicator());
                }

                if (controller.followedEntities.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 60),
                        Icon(CupertinoIcons.person_3, size: 48, color: AppColors.heritageBrownLight.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text('Follow institutions to see them here', style: AppTheme.labelStyle),
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Following (${controller.followedEntities.length})',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    ...controller.followedEntities.map((entry) {
                      final id = entry['entity_id']?.toString() ?? '';
                      final type = entry['entity_type']?.toString() ?? 'organization';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.warmWhite,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(CupertinoIcons.building_2_fill, color: AppColors.templeGold),
                            const SizedBox(width: 12),
                            Expanded(child: Text('$type: $id', style: AppTheme.bodyStyle)),
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              child: Text('Unfollow', style: TextStyle(color: AppColors.heritageBrownLight, fontSize: 13)),
                              onPressed: () {
                                final uid = Get.isRegistered<AuthController>() ? Get.find<AuthController>().currentUserId : '1';
                                controller.unfollow(uid, id, entityType: type);
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
