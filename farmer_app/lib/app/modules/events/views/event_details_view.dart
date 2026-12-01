import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../data/services/event_aggregate_service.dart';
import 'package:dharma_kendra/app/core/widgets/skeleton_widgets.dart';
import '../../auth/controllers/auth_controller.dart';

class EventDetailsController extends GetxController {
  final _aggregateService = EventAggregateService.to;
  final eventId = Get.arguments as String;

  final eventAggregate = Rxn<EventAggregate>();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDetails();
  }

  Future<void> fetchDetails() async {
    isLoading.value = true;
    try {
      eventAggregate.value = await _aggregateService.getEventDetails(eventId);
    } finally {
      isLoading.value = false;
    }
  }

  void register() async {
    isLoading.value = true;
    try {
      final userId = Get.find<AuthController>().currentUserId;

      await _aggregateService.registerForEvent(eventId, userId);
      await fetchDetails();

      Get.snackbar(
        'success'.tr,
        'registered_successfully'.tr,
        backgroundColor: AppColors.libertyGreen.withOpacity(0.1),
        colorText: AppColors.heritageBrown,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to register: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkIn() async {
    isLoading.value = true;
    try {
      final userId = Get.find<AuthController>().currentUserId;
      await _aggregateService.recordAttendance(eventId, userId);
      await fetchDetails();
      Get.snackbar('Success', 'Checked in successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to check in: $e');
    } finally {
      isLoading.value = false;
    }
  }
}

class EventDetailsView extends GetView<EventDetailsController> {
  const EventDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const SkeletonDashboard();
        }

        final aggregate = controller.eventAggregate.value;
        if (aggregate == null) {
          return const Center(child: Text('Event not found'));
        }

        final event = aggregate.event;

        return CustomScrollView(
          slivers: [
            CinematicSliverAppBar(
              title: event.title,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMetaInfo(event),
                    const SizedBox(height: 32),
                    Text(
                      'about_this_experience'.tr,
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      event.description,
                      style: AppTheme.bodyStyle.copyWith(height: 1.6),
                    ),
                    const SizedBox(height: 48),
                    _buildSectionHeader('schedule'.tr),
                    _buildScheduleItem(event.startTime, event.endTime),
                    const SizedBox(height: 32),
                    _buildSectionHeader('teachers_and_guides'.tr),
                    _buildTeachers(event.metadata['teachers']),
                    const SizedBox(height: 32),
                    _buildSectionHeader('organizer'.tr),
                    _buildOrganizer(event.organizationId),
                    const SizedBox(height: 32),
                    _buildSectionHeader('volunteer_opportunities'.tr),
                    _buildVolunteerRoles(event.metadata['volunteer_roles']),
                    const SizedBox(height: 32),
                    _buildSectionHeader('community'.tr),
                    _buildCommunityLink(event.metadata['community_id']),
                    const SizedBox(height: 64),
                    _buildActionButtons(),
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

  Widget _buildMetaInfo(dynamic event) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (event.bannerUrl != null)
          Container(
            height: 200,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: AppColors.templeGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              image: DecorationImage(
                image: NetworkImage(event.bannerUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
        Row(
          children: [
            _buildIconInfo(CupertinoIcons.location, event.location ?? 'TBD'),
            const Spacer(),
            _buildIconInfo(CupertinoIcons.person_3, '${event.capacity.totalLimit ?? 'Unlimited'} seats'),
            const Spacer(),
            if (event.eventType != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: event.eventType == 'virtual'
                      ? AppColors.governmentBlue.withOpacity(0.1)
                      : event.eventType == 'hybrid'
                          ? Colors.teal.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  event.eventType!.capitalizeFirst ?? event.eventType!,
                  style: AppTheme.dataStyle.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (event.categoryName != null)
              _buildIconInfo(CupertinoIcons.tag, event.categoryName!),
            const Spacer(),
            if (!event.isFree && event.priceAmount != null)
              Text(
                '₹${event.priceAmount!.toStringAsFixed(0)}',
                style: AppTheme.subheadingStyle.copyWith(
                  color: AppColors.heritageBrown,
                  fontSize: 20,
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.libertyGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Free',
                  style: AppTheme.captionStyle.copyWith(
                    color: AppColors.libertyGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
          ],
        ),
        if (event.meetingUrl != null) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.blueSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.blueBorder),
            ),
            child: Row(
              children: [
                const Icon(CupertinoIcons.video_camera, color: AppColors.governmentBlue, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    event.meetingUrl!,
                    style: AppTheme.captionStyle.copyWith(fontSize: 12, color: AppColors.governmentBlue),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(CupertinoIcons.link, color: AppColors.governmentBlue, size: 16),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIconInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.templeGold),
        const SizedBox(width: 8),
        Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 12)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title.toUpperCase(),
        style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12),
      ),
    );
  }

  Widget _buildScheduleItem(DateTime start, DateTime? end) {
    final format = DateFormat('EEEE, MMM dd • hh:mm a');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(CupertinoIcons.clock, color: AppColors.heritageBrown),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              '${format.format(start)}${end != null ? ' - ${DateFormat('hh:mm a').format(end)}' : ''}',
              style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final aggregate = controller.eventAggregate.value!;
    final userId = Get.find<AuthController>().currentUserId;
    final isRegistered = aggregate.participants.any((p) => p.userId == userId);

    return Column(
      children: [
        if (!isRegistered)
          DharmaButton(
            label: 'register_now'.tr,
            onPressed: controller.register,
          )
        else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.libertyGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.libertyGreen.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(CupertinoIcons.checkmark_seal_fill, color: AppColors.libertyGreen),
                const SizedBox(width: 12),
                Text('you_are_registered'.tr, style: AppTheme.bodyStyle.copyWith(color: AppColors.libertyGreen)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          DharmaButton(
            label: 'check_in'.tr,
            onPressed: controller.checkIn,
            isPrimary: false,
          ),
        ],
      ],
    );
  }

  Widget _buildVolunteerRoles(dynamic roles) {
    if (roles == null || (roles is List && roles.isEmpty)) {
      return Text('no_volunteer_roles_listed'.tr, style: AppTheme.labelStyle);
    }

    final rolesList = roles as List;

    return Column(
      children: rolesList.map((role) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.warmWhite),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(CupertinoIcons.hand_raised, size: 16, color: AppColors.templeGold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(role['title'] ?? '', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                    Text(role['description'] ?? '', style: AppTheme.labelStyle.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              Text(
                '${role['filled'] ?? 0}/${role['capacity'] ?? 0}',
                style: AppTheme.goldLabelStyle.copyWith(fontSize: 12),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTeachers(dynamic teachers) {
    if (teachers == null || (teachers is List && teachers.isEmpty)) {
      return Text('no_teachers_listed'.tr, style: AppTheme.labelStyle);
    }

    final teachersList = teachers as List;

    return Column(
      children: teachersList.map((teacher) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.warmWhite,
                backgroundImage: teacher['image_url'] != null ? NetworkImage(teacher['image_url']) : null,
                child: teacher['image_url'] == null ? const Icon(CupertinoIcons.person, color: AppColors.templeGold) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(teacher['name'] ?? '', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                    Text(teacher['role'] ?? '', style: AppTheme.labelStyle.copyWith(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCommunityLink(String? communityId) {
    return DharmaCard(
      onTap: () {
        // Navigate to Community Engine
        if (communityId != null) {
          Get.toNamed('/community-chat', arguments: communityId);
        } else {
          Get.snackbar('Coming Soon', 'Community discussion is being set up.');
        }
      },
      child: Row(
        children: [
          const Icon(CupertinoIcons.group, color: AppColors.templeGold),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('join_discussion'.tr, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                Text('connect_with_participants'.tr, style: AppTheme.labelStyle.copyWith(fontSize: 12)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, size: 16, color: AppColors.heritageBrownLight),
        ],
      ),
    );
  }

  Widget _buildOrganizer(String orgId) {
    return Row(
      children: [
        const CircleAvatar(
          backgroundColor: Color(0xFFF5F0E8),
          child: Icon(CupertinoIcons.building_2_fill, color: Color(0xFFD4AF37)),
        ),
        const SizedBox(width: 16),
        Text(orgId.replaceAll('-', ' ').replaceAll('_', ' '), style: TextStyle(fontSize: 16, color: Color(0xFF5A4A3A))),
      ],
    );
  }
}
