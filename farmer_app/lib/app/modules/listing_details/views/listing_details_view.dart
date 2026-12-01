import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../controllers/listing_details_controller.dart';

class ListingDetailsView extends GetView<ListingDetailsController> {
  const ListingDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DharmaAppBar(title: 'Institution'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final hub = controller.hubData.value;
        if (hub == null) {
          return const Center(child: Text('Organization not found'));
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCover(hub.coverUrl),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(hub.name, hub.description, hub.isVerified),
                    const SizedBox(height: 24),
                    _buildActions(),
                    const SizedBox(height: 32),
                    _buildStats(hub.memberCount, hub.volunteerCount),
                    const SizedBox(height: 32),
                    _buildInfo('Tradition', hub.tradition),
                    const SizedBox(height: 16),
                    _buildInfo('Location', hub.location),
                    const SizedBox(height: 32),
                    _buildLearningSection(),
                    const SizedBox(height: 32),
                    _buildCampaigns(),
                    const SizedBox(height: 32),
                    _buildImpact(),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCover(String? coverUrl) {
    final bool hasValidImg = coverUrl != null && coverUrl.isNotEmpty && !coverUrl.contains('placeholder');
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: hasValidImg
          ? Image.network(
              coverUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildCoverPlaceholder(),
            )
          : _buildCoverPlaceholder(),
    );
  }

  Widget _buildCoverPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.governmentBlue, Color(0xFF2E1A7A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.temple_hindu_rounded, size: 64, color: AppColors.templeGold),
      ),
    );
  }

  Widget _buildHeader(String name, String description, bool isVerified) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(name, style: DharmaTypography.h1(text: name, fontSize: 28, color: AppColors.governmentBlue)),
            ),
            if (isVerified) const Icon(Icons.verified_rounded, color: AppColors.libertyGreen),
          ],
        ),
        const SizedBox(height: 12),
        Text(description, style: DharmaTypography.body(fontSize: 16, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: Obx(
            () => FilledButton(
              onPressed: controller.toggleFollow,
              child: Text(controller.isFollowing.value ? 'Following' : 'Follow'),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(
            () => OutlinedButton(
              onPressed: controller.membershipStatus.value == ListingMembershipStatus.inactive
                  ? controller.joinOrganization
                  : null,
              child: Text(
                controller.membershipStatus.value == ListingMembershipStatus.pending
                    ? 'Pending'
                    : 'Join',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStats(int members, int volunteers) {
    return Row(
      children: [
        _buildStat('$members', 'Members'),
        const SizedBox(width: 20),
        _buildStat('$volunteers', 'Volunteers'),
      ],
    );
  }

  Widget _buildStat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: DharmaTypography.h2(fontSize: 24, color: AppColors.governmentBlue)),
            Text(label, style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toTitleCase(), style: DharmaTypography.caption(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.templeGold)),
        const SizedBox(height: 4),
        Text(value, style: DharmaTypography.body(fontSize: 15)),
      ],
    );
  }

  Widget _buildLearningSection() {
    return Obx(() {
      final summary = controller.learningSummary.value;
      if (summary == null || (summary.courses.isEmpty && summary.programs.isEmpty)) {
        return _buildInfo(
          'Learning & Gurukul',
          'This center is preparing its authentic Dharma education catalog.',
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Learning & Gurukul',
            style: DharmaTypography.h3(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.governmentBlue,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'This center offers authentic Dharma education and traditional programs.',
            style: DharmaTypography.body(fontSize: 15),
          ),
          const SizedBox(height: 16),
          ...summary.courses.take(3).map((course) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(course.title, style: DharmaTypography.body(fontSize: 15, fontWeight: FontWeight.w500)),
              subtitle: Text(course.type),
              trailing: const Icon(Icons.chevron_right, size: 16),
              onTap: () => Get.toNamed('/learning/course/${course.id}'),
            );
          }),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => Get.toNamed('/learning-hub'),
            child: const Text('View Learning Hub'),
          ),
        ],
      );
    });
  }

  Widget _buildCampaigns() {
    return Obx(() {
      if (controller.activeCampaigns.isEmpty) {
        return _buildInfo('Active Missions', 'No active missions at this time.');
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Active Missions', style: DharmaTypography.h3(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.governmentBlue)),
          const SizedBox(height: 12),
          ...controller.activeCampaigns.map((campaign) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.warmWhite),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(campaign['title'].toString(), style: DharmaTypography.body(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: campaign['progress'] as double),
                  ],
                ),
              ),
            );
          }),
        ],
      );
    });
  }

  Widget _buildImpact() {
    return Obx(() {
      final impact = controller.impactSummary;
      if (impact.isEmpty) return const SizedBox.shrink();

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.heritageBrown,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Institutional Impact', style: DharmaTypography.h3(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.templeGold)),
            const SizedBox(height: 12),
            Text(
              '${impact['total_meals']} meals served',
              style: AppTheme.bodyStyle.copyWith(color: Colors.white, fontSize: 16),
            ),
            Text(
              '${impact['students_supported']} students supported',
              style: AppTheme.bodyStyle.copyWith(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      );
    });
  }
}
