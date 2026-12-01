import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/constants/charcha_roles.dart';
import 'package:dharma_kendra/app/data/models/charcha_community_model.dart';
import '../controllers/charcha_controller.dart';
import 'community_view.dart';
import 'widgets/community_rules_dialog.dart';

class CharchaView extends GetView<CharchaController> {
  const CharchaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryOrange.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.record_voice_over,
                color: AppColors.primaryOrange,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Charcha · चर्चा',
                  style: DharmaTypography.h3(
                    fontWeight: FontWeight.w800,
                    color: AppColors.governmentBlue,
                    fontSize: 20,
                  ),
                ),
                Text(
                  'Verified Communities & Huddles',
                  style: DharmaTypography.caption(
                    color: AppColors.neutral600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.governmentBlue),
            tooltip: 'Refresh Communities',
            onPressed: () => controller.fetchCommunities(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.communities.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryOrange),
          );
        }

        if (controller.communities.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.forum_outlined, size: 64, color: AppColors.neutral400),
                const SizedBox(height: 16),
                Text(
                  'No Communities Found',
                  style: DharmaTypography.h3(color: AppColors.neutral700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pull down to refresh or check back soon.',
                  style: DharmaTypography.caption(color: AppColors.neutral500),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primaryOrange,
          onRefresh: () => controller.fetchCommunities(),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              _buildIntroBanner(context),
              const SizedBox(height: 18),
              Text(
                'Explore Verified Spaces',
                style: DharmaTypography.title(
                  fontWeight: FontWeight.w700,
                  color: AppColors.governmentBlue,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              ...controller.communities.map((c) => _buildCommunityCard(context, c)),
              const SizedBox(height: 80),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildIntroBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.governmentBlue.withOpacity(0.06),
            AppColors.primaryOrange.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryOrange.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.verified_outlined,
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
                  'Community Voice Verification',
                  style: DharmaTypography.body(
                    fontWeight: FontWeight.w700,
                    color: AppColors.governmentBlue,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Join a community and enter #verification-vc. Introduce yourself to the moderators to unlock voice huddles & text channels.',
                  style: DharmaTypography.caption(
                    color: AppColors.neutral700,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityCard(BuildContext context, CharchaCommunityModel community) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.neutral200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            if (community.myRole == null) {
              final agreed = await CommunityRulesDialog.show(context, community);
              if (agreed == true) {
                await controller.joinCommunity(community);
                Get.to(() => const CommunityView());
              }
            } else {
              controller.openCommunity(community);
              Get.to(() => const CommunityView());
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primaryOrange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          community.name.isNotEmpty ? community.name.substring(0, 1).toUpperCase() : '🕉',
                          style: DharmaTypography.h2(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryOrange,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  community.name,
                                  style: DharmaTypography.title(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.governmentBlue,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              _buildRoleBadge(context, community.myRole),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            community.topic ?? 'Spiritual dialogue and community fellowship',
                            style: DharmaTypography.caption(
                              color: AppColors.neutral600,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (community.description != null && community.description!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    community.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DharmaTypography.body(
                      color: AppColors.neutral700,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.people_alt_outlined, size: 16, color: AppColors.neutral500),
                    const SizedBox(width: 6),
                    Text(
                      '${community.memberCount} members',
                      style: DharmaTypography.caption(
                        color: AppColors.neutral600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      community.myRole == null
                          ? 'Join Community →'
                          : community.isGuest
                              ? 'Enter Verification VC →'
                              : 'Open Channels →',
                      style: DharmaTypography.caption(
                        color: AppColors.primaryOrange,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleBadge(BuildContext context, String? role) {
    if (role == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.neutral200,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'Join',
          style: DharmaTypography.caption(
            fontWeight: FontWeight.w700,
            fontSize: 10,
            color: AppColors.neutral700,
          ),
        ),
      );
    }

    final isMod = CharchaRoles.isModOrAdmin(role);
    final isMember = role == CharchaRoles.member;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isMod
            ? AppColors.primaryOrange.withOpacity(0.15)
            : isMember
                ? Colors.green.withOpacity(0.12)
                : Colors.amber.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isMod) ...[
            const Icon(Icons.shield, size: 12, color: AppColors.primaryOrange),
            const SizedBox(width: 4),
          ],
          Text(
            CharchaRoles.displayLabel(role),
            style: DharmaTypography.caption(
              fontWeight: FontWeight.w700,
              fontSize: 10,
              color: isMod
                  ? AppColors.primaryOrange
                  : isMember
                      ? Colors.green.shade800
                      : Colors.amber.shade900,
            ),
          ),
        ],
      ),
    );
  }
}
