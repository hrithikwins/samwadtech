import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/constants/dharma_roles.dart';
import 'package:dharma_kendra/app/core/widgets/cinematic_app_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/modules/auth/controllers/auth_controller.dart';
import '../controllers/volunteer_pool_controller.dart';
import 'widgets/seva_identity_card.dart';
import 'widgets/volunteer_timeline_view.dart';

class VolunteerProfileView extends GetView<VolunteerPoolController> {
  const VolunteerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Seva Profile'),
          SliverToBoxAdapter(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 100),
                    child: CupertinoActivityIndicator(),
                  ),
                );
              }

              final summary = controller.summary.value;
              final identity = controller.identity.value;

              if (summary == null || identity == null) {
                return const Center(child: Text('No profile data available.'));
              }

              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SevaIdentityCard(summary: summary, identity: identity),
                    const SizedBox(height: 12),
                    Builder(builder: (_) {
                      final user = Get.find<AuthController>().currentUser.value;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.libertyGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.libertyGreen.withOpacity(0.3)),
                        ),
                        child: Text(
                          DharmaRoles.displayLabel(user?.role ?? 'VOLUNTEER'),
                          style: DharmaTypography.caption(
                            fontSize: 12,
                            color: AppColors.libertyGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 32),
                    _buildSectionHeader('Seva Timeline'),
                    VolunteerTimelineView(
                      events: [
                        TimelineEvent(
                          date: 'May 2024',
                          title: 'Joined Seva Platform',
                          description: 'Started the journey of contribution.',
                        ),
                        if (summary.totalHours > 0)
                          TimelineEvent(
                            date: 'June 2024',
                            title: 'First Seva Completed',
                            description: 'Logged initial hours of service.',
                          ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _buildSectionHeader('Organizations Served'),
                    _buildOrganizationsList(),
                    const SizedBox(height: 32),
                    _buildSectionHeader('Top Impact'),
                    _buildImpactGrid(summary.topImpactMetrics),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title.toUpperCase(),
        style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
      ),
    );
  }

  Widget _buildOrganizationsList() {
    if (controller.myOrganizations.isEmpty) {
      return Text('No organizations joined.', style: AppTheme.labelStyle);
    }
    return Column(
      children: controller.myOrganizations.map((org) {
        return DharmaCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(org.organizationId, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Text('${org.currentLeadershipLevel} • Since ${org.joinDate.year}', style: AppTheme.labelStyle),
            trailing: Text('${org.totalHours} hrs', style: AppTheme.goldLabelStyle),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImpactGrid(Map<String, double> impact) {
    if (impact.isEmpty) {
      return Text('Start serving to see your impact here.', style: AppTheme.labelStyle);
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: impact.entries.map((e) {
        return Container(
          width: (Get.width - 64) / 2,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.warmWhite),
          ),
          child: Column(
            children: [
              Text(
                e.value.toString(),
                style: AppTheme.headlineStyle.copyWith(fontSize: 20, color: AppColors.governmentBlue),
              ),
              const SizedBox(height: 4),
              Text(
                e.key.toUpperCase(),
                style: AppTheme.labelStyle.copyWith(fontSize: 10),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
