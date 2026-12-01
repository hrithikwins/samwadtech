import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_empty_state.dart';
import '../../../data/models/institution_post.dart';
import '../controllers/institution_feed_controller.dart';
import 'widgets/institution_category_chips.dart';
import 'widgets/institution_post_card.dart';
import 'institution_topic_view.dart';
import 'institution_topic_chat_view.dart';
import 'seva_donation_payment_view.dart';
import '../../hub/views/hub_screen.dart';
import '../../hub/bindings/hub_binding.dart';

class InstitutionChatView extends StatelessWidget {
  final String institutionId;
  final String name;

  const InstitutionChatView({
    super.key,
    required this.institutionId,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    // Put controller with tag to support multiple instances
    final controller = Get.put(
      InstitutionFeedController(institutionId: institutionId, name: name),
      tag: institutionId,
    );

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
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('lib/images/mandir.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: DharmaTypography.title(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Obx(() => Text(
                        '${controller.followerCount.value} followers \u00B7 Verified Institution',
                        style: DharmaTypography.caption(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.record_voice_over_rounded, color: AppColors.governmentBlue, size: 22),
            tooltip: 'Join Voice Space',
            onPressed: () {
              HubBinding().dependencies();
              Get.to(() => HubScreen(hubId: 'org_$institutionId'));
            },
          ),
          Obx(() {
            final isEnrolled = controller.isEnrolled;
            final Color bgColor = isEnrolled ? AppColors.governmentBlue : const Color(0xFF198754);
            final String label = isEnrolled ? 'Topic Space' : 'Join Circle';
            final IconData? icon = isEnrolled ? Icons.space_dashboard_rounded : null;

            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Material(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () {
                      if (isEnrolled) {
                        Get.to(() => InstitutionTopicView(
                              institutionId: institutionId,
                              name: name,
                            ));
                      } else {
                        _showProgressiveAccessSheet(context, controller);
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, size: 14, color: Colors.white),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            label,
                            style: DharmaTypography.caption(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.governmentBlue,
            ),
          );
        }

        final filtered = controller.filteredPosts;

        return Column(
          children: [
            // Filter Chips
            InstitutionCategoryChips(
              selectedFilter: controller.selectedFilter.value,
              onFilterSelected: (val) {
                controller.selectedFilter.value = val;
              },
            ),

            const SizedBox(height: 8),

            // Topic Space Banner Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              child: TapScaleEffect(
                onTap: () {
                  if (controller.isEnrolled) {
                    Get.to(() => InstitutionTopicView(
                          institutionId: institutionId,
                          name: name,
                        ));
                  } else {
                    _showProgressiveAccessSheet(context, controller);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.governmentBlue,
                        Color(0xFF2B1680),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.governmentBlue.withOpacity(0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.forum_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Topic Discussion Wings',
                              style: DharmaTypography.title(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.isEnrolled ? 'Tap to join active volunteer & study rooms' : 'Enroll to unlock interactive discussion rooms',
                              style: DharmaTypography.caption(
                                fontSize: 11,
                                color: Colors.white.withOpacity(0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Feed
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: DharmaEmptyState(
                        icon: Icons.feed_outlined,
                        title: 'No Feed Updates Yet',
                        description: 'There are currently no active announcements or circulars in this category for $name.',
                        buttonLabel: 'Refresh Feed',
                        onButtonPressed: () => controller.fetchData(),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final post = filtered[index];
                        return InstitutionPostCard(
                          post: post,
                          onTap: () {
                            if (controller.isEnrolled) {
                              _handlePostAction(context, post);
                            } else {
                              _showProgressiveAccessSheet(context, controller);
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }

  void _handlePostAction(BuildContext context, InstitutionPost post) {
    if (post.postType == InstitutionPostType.announcement) {
      Get.to(
        () => const InstitutionTopicChatView(),
        arguments: {
          'institutionId': institutionId,
          'topicSlug': 'communications',
          'topicTitle': post.title,
          'institutionName': name,
        },
      );
    } else if (post.postType == InstitutionPostType.event) {
      _handleEventAction(context, post);
    } else if (post.postType == InstitutionPostType.seva) {
      _handleSevaAction(context, post);
    } else if (post.postType == InstitutionPostType.program) {
      Get.to(
        () => const InstitutionTopicChatView(),
        arguments: {
          'institutionId': institutionId,
          'topicSlug': 'programs',
          'topicTitle': post.title,
          'institutionName': name,
        },
      );
    } else {
      Get.to(
        () => const InstitutionTopicChatView(),
        arguments: {
          'institutionId': institutionId,
          'topicSlug': 'communications',
          'topicTitle': post.title,
          'institutionName': name,
        },
      );
    }
  }

  void _handleEventAction(BuildContext context, InstitutionPost post) {
    final storage = GetStorage();
    final key = 'registered_events_$institutionId';
    final List<dynamic> registered = storage.read<List>(key) ?? [];

    if (registered.contains(post.id)) {
      Get.to(
        () => const InstitutionTopicChatView(),
        arguments: {
          'institutionId': institutionId,
          'topicSlug': 'events',
          'topicTitle': '${post.title} Chat',
          'institutionName': name,
        },
      );
    } else {
      _showEventRegistrationSheet(context, post);
    }
  }

  void _showEventRegistrationSheet(BuildContext context, InstitutionPost post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.bottomSheet)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.blueBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.blueLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.calendar_month_outlined, color: AppColors.governmentBlue, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.title,
                            style: DharmaTypography.title(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            (post.subtitle != null && post.subtitle!.isNotEmpty) ? post.subtitle! : 'Official Temple Event',
                            style: DharmaTypography.caption(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.blueBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 16, color: AppColors.governmentBlue),
                          const SizedBox(width: 8),
                          Text('Venue: ', style: DharmaTypography.caption(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          Expanded(child: Text(post.metadata['venue']?.toString() ?? 'Main Temple Premises', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textSecondary))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.people_outline_rounded, size: 16, color: AppColors.governmentBlue),
                          const SizedBox(width: 8),
                          Text('Slots: ', style: DharmaTypography.caption(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          Expanded(child: Text('${post.memberCount} Devotees Attending', style: DharmaTypography.caption(fontSize: 12, color: const Color(0xFF198754), fontWeight: FontWeight.w600))),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                DharmaButton(
                  label: 'Confirm Event Registration',
                  isPrimary: true,
                  onPressed: () {
                    final storage = GetStorage();
                    final key = 'registered_events_$institutionId';
                    final List<dynamic> registered = storage.read<List>(key) ?? [];
                    if (!registered.contains(post.id)) {
                      registered.add(post.id);
                      storage.write(key, registered);
                    }
                    Get.back();
                    Get.snackbar(
                      'Registered Successfully!',
                      'You are registered for ${post.title}. Joining event chat...',
                      backgroundColor: const Color(0xFF198754),
                      colorText: Colors.white,
                      snackPosition: SnackPosition.BOTTOM,
                      margin: const EdgeInsets.all(16),
                    );
                    Get.to(
                      () => const InstitutionTopicChatView(),
                      arguments: {
                        'institutionId': institutionId,
                        'topicSlug': 'events',
                        'topicTitle': '${post.title} Chat',
                        'institutionName': name,
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleSevaAction(BuildContext context, InstitutionPost post) {
    Get.to(
      () => SevaDonationPaymentView(
        title: post.title,
        subtitle: post.subtitle,
        description: post.metadata['body']?.toString() ?? post.subtitle,
        institutionId: institutionId,
        institutionName: name,
      ),
    );
  }

  void _showProgressiveAccessSheet(BuildContext context, InstitutionFeedController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.bottomSheet)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top handle
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.blueBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  'Unlock Topic Space',
                  style: DharmaTypography.h3(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enroll to participate in discussions, coordinate volunteer work, and access study circles.',
                  style: DharmaTypography.caption(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // Benefits List
                _buildBenefitItem(Icons.menu_book_rounded, 'Study Circles', 'Weekly discussions and learning programs'),
                const SizedBox(height: 12),
                _buildBenefitItem(Icons.handshake_rounded, 'Volunteer Wing', 'Participate in Temple Seva opportunities'),
                const SizedBox(height: 12),
                _buildBenefitItem(Icons.forum_rounded, 'Discussions', 'Chat and interact with the local community'),
                const SizedBox(height: 24),

                // Button
                DharmaButton(
                  label: 'Enroll Now',
                  isPrimary: true,
                  onPressed: () async {
                    Get.back();
                    await controller.joinInstitution();
                    Get.to(() => InstitutionTopicView(
                          institutionId: institutionId,
                          name: name,
                        ));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.blueLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: AppColors.governmentBlue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: DharmaTypography.body(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: DharmaTypography.caption(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
