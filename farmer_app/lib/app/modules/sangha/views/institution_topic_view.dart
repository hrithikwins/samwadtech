import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_empty_state.dart';
import '../controllers/institution_feed_controller.dart';
import 'institution_topic_chat_view.dart';
import 'widgets/institution_post_card.dart';

class InstitutionTopicView extends StatelessWidget {
  final String institutionId;
  final String name;

  const InstitutionTopicView({
    super.key,
    required this.institutionId,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<InstitutionFeedController>(tag: institutionId)
        ? Get.find<InstitutionFeedController>(tag: institutionId)
        : Get.put(InstitutionFeedController(institutionId: institutionId, name: name), tag: institutionId);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.blueBorder,
            height: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.governmentBlue, size: 18),
          onPressed: () => Get.back(),
        ),
        title: Text(
          '$name \u00B7 Discussion Wings',
          style: DharmaTypography.title(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.wings.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.governmentBlue),
          );
        }

        if (controller.wings.isEmpty) {
          return Center(
            child: DharmaEmptyState(
              icon: Icons.forum_outlined,
              title: 'No Discussion Wings Yet',
              description: 'Active discussion circles for seva, study, and governance will appear here.',
              buttonLabel: 'Refresh Wings',
              onButtonPressed: () => controller.fetchData(),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.82,
          ),
          itemCount: controller.wings.length,
          itemBuilder: (context, index) {
            final wing = controller.wings[index];
            final wingPosts = controller.posts.where((p) => p.wingId == wing.id || p.wingName?.toLowerCase() == wing.name.toLowerCase()).toList();

            final String wingLabel = wing.wingKey.replaceAll('_', ' ').toUpperCase();
            final IconData icon = _getLucideStyleIcon(wing.wingKey, wing.name);

            return _buildGridTopicCard(
              context,
              title: wing.name,
              wingLabel: wingLabel,
              postCount: wingPosts.length,
              icon: icon,
              onTap: () => _navigateToChat(wing.wingKey, wing.name),
            );
          },
        );
      }),
    );
  }

  void _navigateToChat(String slug, String title) {
    Get.to(
      () => const InstitutionTopicChatView(),
      arguments: {
        'institutionId': institutionId,
        'topicSlug': slug,
        'topicTitle': title,
        'institutionName': name,
      },
    );
  }

  IconData _getLucideStyleIcon(String wingKey, String name) {
    final key = wingKey.toLowerCase();
    final n = name.toLowerCase();
    if (key.contains('governance') || n.contains('governance')) return Icons.shield_outlined;
    if (key.contains('program') || n.contains('program')) return Icons.school_outlined;
    if (key.contains('event') || n.contains('event')) return Icons.calendar_month_outlined;
    if (key.contains('volunteer') || n.contains('volunteer') || n.contains('seva')) return Icons.handshake_outlined;
    if (key.contains('donation') || n.contains('donation')) return Icons.favorite_border_rounded;
    if (key.contains('communication') || n.contains('communication')) return Icons.campaign_outlined;
    if (key.contains('youth') || n.contains('youth')) return Icons.sports_esports_outlined;
    if (key.contains('women') || n.contains('women')) return Icons.face_3_outlined;
    if (key.contains('outreach') || n.contains('outreach')) return Icons.near_me_outlined;
    if (key.contains('support') || n.contains('support')) return Icons.support_agent_outlined;
    return Icons.forum_outlined;
  }

  Widget _buildGridTopicCard(
    BuildContext context, {
    required String title,
    required String wingLabel,
    required int postCount,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return TapScaleEffect(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: AppColors.blueBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.blueLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        size: 22,
                        color: AppColors.governmentBlue,
                      ),
                    ),
                    if (postCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF198754).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$postCount posts',
                          style: DharmaTypography.caption(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF198754),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: DharmaTypography.title(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      wingLabel,
                      style: DharmaTypography.caption(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.governmentBlue,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.governmentBlue.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 10,
                    color: AppColors.governmentBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
