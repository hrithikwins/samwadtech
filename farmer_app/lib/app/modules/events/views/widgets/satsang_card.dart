import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dharma_kendra/domain/events/entities/event.dart';
import '../../../../core/theme/app_colors.dart';

class SatsangCard extends StatelessWidget {
  final Event event;
  final VoidCallback onJoin;

  const SatsangCard({
    super.key,
    required this.event,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM dd, yyyy').format(event.startTime);
    final timeStr = DateFormat('hh:mm a').format(event.startTime);
    final isOnline = event.eventType == 'virtual';
    final isHybrid = event.eventType == 'hybrid';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.governmentBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.group_outlined, color: AppColors.governmentBlue, size: 24),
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
                        event.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.governmentBlue,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.governmentBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isOnline ? 'Online' : (isHybrid ? 'Hybrid' : 'Offline'),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.governmentBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 13, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(dateStr, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(width: 12),
                    Icon(Icons.access_time, size: 13, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(timeStr, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
                if (event.location != null && !isOnline) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 13, color: AppColors.textTertiary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          event.location!,
                          style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onJoin,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.governmentBlue,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(
                child: Text(
                  isOnline ? 'Join' : 'Attend',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
