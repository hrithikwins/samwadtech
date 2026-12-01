import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dharma_kendra/domain/events/entities/event.dart';
import '../../../../core/theme/app_colors.dart';

class RetreatCard extends StatelessWidget {
  final Event event;
  final VoidCallback onKnowMore;

  const RetreatCard({
    super.key,
    required this.event,
    required this.onKnowMore,
  });

  @override
  Widget build(BuildContext context) {
    final startStr = DateFormat('MMM dd').format(event.startTime);
    final endStr = event.endTime != null ? DateFormat('MMM dd').format(event.endTime!) : '';
    final duration = event.endTime != null
        ? '${event.endTime!.difference(event.startTime).inDays + 1} days'
        : '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 80,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.governmentBlue.withOpacity(0.04),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
            ),
            child: Center(
              child: Icon(Icons.nature_people_outlined, size: 36, color: AppColors.governmentBlue.withOpacity(0.5)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.governmentBlue,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text('$startStr - $endStr', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                  ],
                ),
                if (event.location != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 12, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          event.location!,
                          style: TextStyle(fontSize: 10, color: AppColors.textTertiary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(duration, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (!event.isFree && event.priceAmount != null)
                      Text(
                        '\u{20B9}${event.priceAmount!.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.governmentBlue,
                        ),
                      )
                    else
                      Text(
                        'Free',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.governmentBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onKnowMore,
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.governmentBlue,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            'Know More',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
