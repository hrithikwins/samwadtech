import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/cinematic_app_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/modules/volunteer_pool/controllers/volunteer_pool_controller.dart';
import 'volunteer_opportunities_view.dart';
import 'volunteer_profile_view.dart';
import 'volunteer_leaderboard_view.dart';
import 'widgets/seva_identity_card.dart';
import 'widgets/volunteer_empty_state.dart';

class VolunteerPoolView extends GetView<VolunteerPoolController> {
  const VolunteerPoolView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(
            title: controller.title,
            trailing: [
              IconButton(
                onPressed: () => Get.to(() => const VolunteerProfileView()),
                icon: const Icon(CupertinoIcons.person_circle),
              ),
              IconButton(
                onPressed: () => Get.to(() => const VolunteerLeaderboardView()),
                icon: const Icon(CupertinoIcons.graph_square),
              ),
            ],
          ),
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

              if (controller.summary.value == null || controller.identity.value == null) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: VolunteerEmptyState(
                    title: 'Begin Your Seva Journey',
                    message: 'Discover opportunities to serve and build your spiritual identity through contribution.',
                    ctaLabel: 'Find Opportunities',
                    onCtaPressed: () => Get.to(() => const VolunteerOpportunitiesView()),
                    icon: CupertinoIcons.heart_fill,
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SevaIdentityCard(
                      summary: controller.summary.value!,
                      identity: controller.identity.value!,
                    ),
                    const SizedBox(height: 32),
                    _buildSectionHeader('My Organizations'),
                    _buildMyOrganizations(),
                    const SizedBox(height: 32),
                    _buildSectionHeader('Upcoming Seva Opportunities'),
                    _buildOpportunities(),
                    const SizedBox(height: 40),
                    CupertinoButton(
                      color: AppColors.governmentBlue,
                      borderRadius: BorderRadius.circular(8),
                      onPressed: () => Get.to(() => const VolunteerOpportunitiesView()),
                      child: const Center(
                        child: Text(
                          'Explore All Opportunities',
                          style: TextStyle(color: AppColors.white),
                        ),
                      ),
                    ),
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
        title,
        style: AppTheme.headlineStyle.copyWith(fontSize: 22),
      ),
    );
  }

  Widget _buildMyOrganizations() {
    if (controller.myOrganizations.isEmpty) {
      return Text('Not joined any organization yet.', style: AppTheme.labelStyle);
    }
    return Column(
      children: controller.myOrganizations.map((org) {
        return DharmaCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(org.organizationId, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Text('Status: ${org.status} • ${org.currentLeadershipLevel}', style: AppTheme.labelStyle),
            trailing: const Icon(CupertinoIcons.chevron_right, size: 16),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOpportunities() {
    if (controller.availableOpportunities.isEmpty) {
      return Text('No opportunities available right now.', style: AppTheme.labelStyle);
    }
    return Column(
      children: controller.availableOpportunities.take(3).map((opp) {
        return DharmaCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(opp.title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(opp.category, style: AppTheme.labelStyle),
                    ],
                  ),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: AppColors.warmWhite,
                  onPressed: () => controller.joinOpportunity(opp.id),
                  child: const Text('Join', style: TextStyle(color: AppColors.governmentBlue, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
