import 'package:flutter/cupertino.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';

class VolunteerTimelineView extends StatelessWidget {
  final List<TimelineEvent> events;

  const VolunteerTimelineView({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Center(
        child: Text('No history yet.', style: AppTheme.labelStyle),
      );
    }

    return Column(
      children: events.map((event) => _buildTimelineItem(event)).toList(),
    );
  }

  Widget _buildTimelineItem(TimelineEvent event) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.templeGold,
                ),
              ),
              Expanded(
                child: Container(
                  width: 2,
                  color: AppColors.warmWhite,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.date,
                    style: AppTheme.labelStyle.copyWith(fontSize: 10),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.title,
                    style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    event.description,
                    style: AppTheme.labelStyle,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineEvent {
  final String date;
  final String title;
  final String description;

  TimelineEvent({
    required this.date,
    required this.title,
    required this.description,
  });
}
