import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/study_circle_hub_controller.dart';

class StudyCircleHubView extends GetView<StudyCircleHubController> {
  const StudyCircleHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator());
        }

        final community = controller.community.value;
        final data = controller.organizationData;

        return CustomScrollView(
          slivers: [
            CinematicSliverAppBar(
              title: community?.name ?? data?['name']?.toString() ?? 'Study Circle',
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(community, data),
                    const SizedBox(height: 24),
                    _buildJoinCard(),
                    const SizedBox(height: 32),
                    _buildDescription(community, data),
                    const SizedBox(height: 32),
                    _buildDiscussionLink(),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader(dynamic community, dynamic data) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.light.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(CupertinoIcons.book_circle, color: AppColors.templeGold, size: 32),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                community?.name ?? data?['name']?.toString() ?? 'Study Circle',
                style: AppTheme.headlineStyle.copyWith(fontSize: 24),
              ),
              if (community?.description != null)
                Text(
                  community!.description,
                  style: AppTheme.labelStyle.copyWith(fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildJoinCard() {
    return DharmaCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.isMember.value ? 'You are a member' : 'Join this Study Circle',
                    style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Participate in discussions and learning',
                    style: AppTheme.labelStyle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            DharmaButton(
              label: controller.isMember.value ? 'Member' : 'Join',
              onPressed: controller.isMember.value ? () {} : () { controller.joinCircle(); },
              isPrimary: !controller.isMember.value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescription(dynamic community, dynamic data) {
    final desc = community?.description ?? data?['description']?.toString() ?? '';
    if (desc.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ABOUT',
          style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Text(
          desc,
          style: AppTheme.bodyStyle.copyWith(height: 1.6),
        ),
      ],
    );
  }

  Widget _buildDiscussionLink() {
    return DharmaCard(
      onTap: controller.navigateToChat,
      child: Row(
        children: [
          const Icon(CupertinoIcons.chat_bubble_text, color: AppColors.templeGold),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Group Discussion', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                Text('Connect with fellow seekers', style: AppTheme.labelStyle.copyWith(fontSize: 12)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, size: 16, color: AppColors.heritageBrownLight),
        ],
      ),
    );
  }
}
