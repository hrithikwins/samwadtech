import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/consultation/consultation_models.dart';

class ConsultationTimelineWidget extends StatelessWidget {
  final List<ConsultationTimelineEvent> events;

  const ConsultationTimelineWidget({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TIMELINE', style: AppTheme.goldLabelStyle),
          const SizedBox(height: 12),
          Column(
            children: events.map((e) => _buildTimelineItem(e)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(ConsultationTimelineEvent e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                    color: AppColors.templeGold, shape: BoxShape.circle),
              ),
              Container(width: 2, height: 30, color: AppColors.warmWhite),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat('dd MMM, HH:mm').format(e.createdAt),
                    style: AppTheme.labelStyle.copyWith(fontSize: 10)),
                Text(e.title,
                    style: AppTheme.bodyStyle
                        .copyWith(fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
