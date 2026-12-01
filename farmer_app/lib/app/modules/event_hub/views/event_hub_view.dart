import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/event_hub_controller.dart';

class EventHubView extends GetView<EventHubController> {
  const EventHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Obx(() {
        if (controller.isLoading.value && controller.eventAggregate.value == null) {
          return const Center(child: CupertinoActivityIndicator());
        }

        final aggregate = controller.eventAggregate.value;
        if (aggregate == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(CupertinoIcons.exclamationmark_triangle, size: 48, color: AppColors.heritageBrownLight),
                const SizedBox(height: 16),
                Text('Event not found', style: AppTheme.headlineStyle),
              ],
            ),
          );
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
                    _buildHeader(event),
                    const SizedBox(height: 32),
                    _buildDescription(event),
                    const SizedBox(height: 32),
                    _buildSchedule(event),
                    const SizedBox(height: 32),
                    _buildParticipants(aggregate),
                    const SizedBox(height: 32),
                    _buildActions(),
                    const SizedBox(height: 32),
                    _buildChatLink(),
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

  Widget _buildHeader(dynamic event) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.templeGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(CupertinoIcons.calendar, color: AppColors.templeGold, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: AppTheme.headlineStyle.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  if (event.location != null)
                    Text(
                      event.location!,
                      style: AppTheme.labelStyle.copyWith(fontSize: 13),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildInfoChip(CupertinoIcons.person_3, '${event.capacity.totalLimit ?? 'N/A'} seats'),
            const SizedBox(width: 12),
            _buildInfoChip(CupertinoIcons.tag, event.categoryId),
            if (event.virtualLink != null) ...[
              const SizedBox(width: 12),
              _buildInfoChip(CupertinoIcons.videocam, 'Virtual'),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.templeGold),
          const SizedBox(width: 6),
          Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildDescription(dynamic event) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ABOUT THIS EVENT',
          style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Text(
          event.description,
          style: AppTheme.bodyStyle.copyWith(height: 1.6),
        ),
      ],
    );
  }

  Widget _buildSchedule(dynamic event) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SCHEDULE',
          style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Container(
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
                  _formatSchedule(event.startTime, event.endTime),
                  style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatSchedule(DateTime start, DateTime? end) {
    final format = DateFormat('EEEE, MMM dd • hh:mm a');
    if (end != null) {
      return '${format.format(start)} - ${DateFormat('hh:mm a').format(end)}';
    }
    return format.format(start);
  }

  Widget _buildParticipants(dynamic aggregate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PARTICIPANTS (${aggregate.participants.length})',
          style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12),
        ),
        const SizedBox(height: 12),
        if (aggregate.participants.isEmpty)
          Text('No participants yet', style: AppTheme.labelStyle)
        else
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: aggregate.participants.length.clamp(0, 10),
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final p = aggregate.participants[i];
                return CircleAvatar(
                  backgroundColor: AppColors.warmWhite,
                  child: Text(
                    '${i + 1}',
                    style: AppTheme.labelStyle.copyWith(color: AppColors.templeGold),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        if (!controller.isRegistered.value)
          DharmaButton(
            label: 'Register Now',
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
                Text('You are registered', style: AppTheme.bodyStyle.copyWith(color: AppColors.libertyGreen)),
              ],
            ),
          ),
          if (!controller.isCheckedIn.value) ...[
            const SizedBox(height: 12),
            DharmaButton(
              label: 'Check In',
              onPressed: controller.checkIn,
              isPrimary: false,
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildChatLink() {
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
                Text('Event Discussion', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                Text('Connect with participants', style: AppTheme.labelStyle.copyWith(fontSize: 12)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, size: 16, color: AppColors.heritageBrownLight),
        ],
      ),
    );
  }
}
