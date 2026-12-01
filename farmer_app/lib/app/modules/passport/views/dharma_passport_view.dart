import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/constants/dharma_roles.dart';
import 'package:dharma_kendra/app/modules/auth/controllers/auth_controller.dart';
import 'package:dharma_kendra/app/modules/pilgrimage/controllers/pilgrimage_controller.dart';

class DharmaPassportView extends GetView<PilgrimageController> {
  const DharmaPassportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dharma Passport',
          style: DharmaTypography.h3(color: AppColors.white),
        ),
        backgroundColor: AppColors.governmentBlue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 24),
            _buildSectionTitle('Temple Visits'),
            _buildVisitsSummary(),
            const SizedBox(height: 24),
            _buildSectionTitle('Pilgrimages'),
            _buildPilgrimageSummary(),
            const SizedBox(height: 24),
            _buildSectionTitle('Sacred Milestones'),
            _buildMilestonesSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    final displayName = user?.name.isNotEmpty == true ? user!.name : 'Dharmic Seeker';
    final roleBadge = DharmaRoles.passportBadge(user?.role, category: user?.category);

    return Row(
      children: [
        const CircleAvatar(
          radius: 40,
          backgroundColor: AppColors.templeGold,
          child: Icon(Icons.person, size: 40, color: Colors.white),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayName,
              style: DharmaTypography.h2(color: AppColors.governmentBlue),
            ),
            Text(
              roleBadge,
              style: DharmaTypography.caption(
                color: AppColors.templeGold,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toTitleCase(),
        style: DharmaTypography.title(
          fontSize: 16,
          color: AppColors.governmentBlue,
        ),
      ),
    );
  }

  Widget _buildVisitsSummary() {
    return Obx(() {
      final data = controller.hubData.value;
      final count = data?.recentVisits.length ?? 0;
      return Card(
        child: ListTile(
          leading: const Icon(Icons.temple_hindu, color: AppColors.heritageBrown),
          title: Text(
            '$count Total Visits',
            style: DharmaTypography.bodyStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Keep exploring sacred sites',
            style: DharmaTypography.caption(),
          ),
        ),
      );
    });
  }

  Widget _buildPilgrimageSummary() {
    return Obx(() {
      final data = controller.hubData.value;
      final activeCount = data?.myJourneys.length ?? 0;
      final completedCount = data?.certificates.length ?? 0;
      return Column(
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.route, color: AppColors.heritageBrown),
              title: Text(
                '$activeCount Active Journeys',
                style: DharmaTypography.bodyStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '$completedCount Completed Routes',
                style: DharmaTypography.caption(),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildMilestonesSummary() {
    return Obx(() {
      final visits = controller.hubData.value?.recentVisits.length ?? 0;
      final title = visits > 0 ? '$visits Sacred Visits' : 'Sacred Milestones';
      final subtitle = visits > 0 ? 'Verified on Dharma Kendra Ledger' : 'Visit sacred shrines to unlock milestones';
      return Card(
        child: ListTile(
          leading: const Icon(Icons.emoji_events, color: AppColors.templeGold),
          title: Text(
            title,
            style: DharmaTypography.bodyStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            subtitle,
            style: DharmaTypography.caption(),
          ),
        ),
      );
    });
  }
}
