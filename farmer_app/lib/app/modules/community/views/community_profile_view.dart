import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';
import 'package:dharma_kendra/app/modules/community/controllers/community_profile_controller.dart';
import 'package:dharma_kendra/domain/community/entities/membership_status.dart';
import 'package:dharma_kendra/domain/community/entities/community_type.dart';
import 'package:dharma_kendra/domain/activity/entities/activity_entities.dart';

class CommunityProfileView extends GetView<CommunityProfileController> {
  const CommunityProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<CommunityProfileController>()) {
      Get.put(CommunityProfileController());
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator());
        }
        return CustomScrollView(
          slivers: [
            _buildSliverAppBar(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildIdentityHeader(),
                    const SizedBox(height: 32),
                    _buildJoinAction(),
                    const SizedBox(height: 40),
                    _buildIdentityDetails(),
                    const SizedBox(height: 40),
                    _buildSpecializedSection(),
                    const SizedBox(height: 40),
                    _buildCommunityTimeline(),
                    const SizedBox(height: 48),
                    _buildTabBar(),
                    const SizedBox(height: 32),
                    _buildDynamicContent(),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.heritageBrown,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.heritageBrown, Color(0xFF2C1810)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Icon(Icons.groups_rounded, size: 64, color: AppColors.templeGold),
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityHeader() {
    final community = controller.aggregate.value?.community;
    final type = community?.type ?? CommunityType.studyCircle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                community?.name ?? 'Bhagavad Gita Study Circle',
                style: AppTheme.headlineStyle.copyWith(fontSize: 28),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.templeGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.templeGold),
              ),
              child: Text(
                type.name.toUpperCase(),
                style: AppTheme.goldLabelStyle.copyWith(fontSize: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          community?.description ?? 'A dedicated circle for deep study and contemplation.',
          style: AppTheme.bodyStyle.copyWith(height: 1.5),
        ),
      ],
    );
  }

  Widget _buildIdentityDetails() {
    final community = controller.aggregate.value?.community;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warmWhite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIdentityInfoRow('Purpose', community?.purpose ?? 'Collective growth and study.'),
          if (community?.tradition != null) ...[
            const SizedBox(height: 16),
            _buildIdentityInfoRow('Tradition', community!.tradition!),
          ],
          const SizedBox(height: 16),
          _buildIdentityInfoRow('Values', (community?.values ?? ['Seva', 'Sadhana', 'Satsang']).join(', ')),
        ],
      ),
    );
  }

  Widget _buildIdentityInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTheme.goldLabelStyle.copyWith(fontSize: 10, letterSpacing: 1)),
        const SizedBox(height: 4),
        Text(value, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
      ],
    );
  }

  Widget _buildJoinAction() {
    return Obx(() {
      final status = controller.membershipStatus.value;
      if (status == MembershipStatus.approved) {
        return DharmaButton(label: 'MEMBER_ACTIVE'.tr, onPressed: () {}, isPrimary: false);
      } else if (status == MembershipStatus.pending) {
        return DharmaButton(label: 'REQUEST_PENDING'.tr, onPressed: () {}, isPrimary: false);
      }
      return DharmaButton(label: 'JOIN_SANGHA'.tr, onPressed: controller.joinCommunity);
    });
  }

  Widget _buildSpecializedSection() {
    final type = controller.aggregate.value?.community.type ?? CommunityType.studyCircle;

    switch (type) {
      case CommunityType.studyCircle:
        return _buildStudyCircleModule();
      case CommunityType.volunteer:
        return _buildVolunteerModule();
      case CommunityType.pilgrimage:
        return _buildPilgrimageModule();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStudyCircleModule() {
    // Check for empty state
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildModuleHeader('Curriculum', CupertinoIcons.book),
        const SizedBox(height: 16),
        _buildEmptyStateModule('No active courses.', 'Start Study Circle'),
      ],
    );
  }

  Widget _buildVolunteerModule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildModuleHeader('Open Opportunities', CupertinoIcons.hand_raised),
        const SizedBox(height: 16),
        _buildEmptyStateModule('No active opportunities.', 'Post Seva Opportunity'),
      ],
    );
  }

  Widget _buildPilgrimageModule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildModuleHeader('Active Routes', CupertinoIcons.map),
        const SizedBox(height: 16),
        _buildEmptyStateModule('No active yatra groups.', 'Start Yatra Group'),
      ],
    );
  }

  Widget _buildEmptyStateModule(String message, String cta) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.warmWhite.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warmWhite),
      ),
      child: Column(
        children: [
          Text(message, style: AppTheme.bodyStyle.copyWith(color: AppColors.heritageBrownLight)),
          const SizedBox(height: 16),
          DharmaButton(label: cta, onPressed: () {}, isPrimary: false),
        ],
      ),
    );
  }

  Widget _buildCommunityTimeline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildModuleHeader('Community History', CupertinoIcons.time),
        const SizedBox(height: 16),
        _buildTimelineItem('Founded', 'Sangha was established.', 'Jan 2024'),
        _buildTimelineItem('100 Members', 'Reached our first major milestone.', 'Mar 2024'),
        _buildTimelineItem('First Seva Event', 'Collective annadanam drive.', 'Apr 2024'),
      ],
    );
  }

  Widget _buildTimelineItem(String title, String desc, String date) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.templeGold),
              ),
              Container(width: 2, height: 40, color: AppColors.warmWhite),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold)),
                Text(desc, style: AppTheme.bodyStyle.copyWith(fontSize: 12)),
              ],
            ),
          ),
          Text(date, style: AppTheme.goldLabelStyle.copyWith(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildModuleHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.templeGold, size: 18),
        const SizedBox(width: 8),
        Text(title.toUpperCase(), style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 1)),
      ],
    );
  }

  Widget _buildTabBar() {
    return Row(
      children: [
        _buildTabItem('Feed', true),
        _buildTabItem('Members', false),
        _buildTabItem('Achievements', false),
      ],
    );
  }

  Widget _buildTabItem(String label, bool isActive) {
    return Padding(
      padding: const EdgeInsets.only(right: 32),
      child: Column(
        children: [
          Text(
            label,
            style: AppTheme.labelStyle.copyWith(
              color: isActive ? AppColors.heritageBrown : AppColors.heritageBrownLight,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 20,
              height: 2,
              color: AppColors.templeGold,
            ),
        ],
      ),
    );
  }

  Widget _buildDynamicContent() {
    // Current default is Feed
    return Obx(() {
      if (controller.feedItems.isEmpty) {
        return _buildEmptyStateModule('No activity yet.', 'Post First Update');
      }
      return Column(
        children: controller.feedItems.map((item) => _buildActivityCard(item)).toList(),
      );
    });
  }

  Widget _buildActivityCard(Activity item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warmWhite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.metadata.data['title']?.toString() ?? item.type.name,
            style: AppTheme.headlineStyle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            item.metadata.data['description']?.toString() ?? item.source.name,
            style: AppTheme.bodyStyle.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
