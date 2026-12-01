import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dharma_kendra/domain/events/entities/event.dart';
import '../../../../core/theme/app_colors.dart';

class EventRegistrationCard extends StatelessWidget {
  final Event event;
  final String status;
  final VoidCallback onViewDetails;

  const EventRegistrationCard({
    super.key,
    required this.event,
    required this.status,
    required this.onViewDetails,
  });

  Color _statusColor() {
    switch (status) {
      case 'confirmed':
        return AppColors.governmentBlue;
      case 'checked_in':
      case 'attended':
        return AppColors.governmentBlue;
      case 'waitlisted':
        return Colors.orange;
      case 'interested':
        return AppColors.governmentBlue;
      default:
        return AppColors.textTertiary;
    }
  }

  String _statusLabel() {
    switch (status) {
      case 'interested':
        return 'Interested';
      case 'registered':
        return 'Registered';
      case 'confirmed':
        return 'Confirmed';
      case 'checked_in':
        return 'Checked In';
      case 'attended':
        return 'Attended';
      case 'waitlisted':
        return 'Waitlisted';
      default:
        return status;
    }
  }

  IconData _statusIcon() {
    switch (status) {
      case 'confirmed':
        return Icons.check_circle;
      case 'attended':
      case 'checked_in':
        return Icons.check_circle;
      case 'waitlisted':
        return Icons.hourglass_empty;
      case 'interested':
        return Icons.favorite_border;
      default:
        return Icons.event;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM dd, yyyy').format(event.startTime);
    final daysUntil = event.startTime.difference(DateTime.now()).inDays;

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
            width: 4,
            height: 80,
            decoration: BoxDecoration(
              color: _statusColor(),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 16),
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
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: _statusColor().withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_statusIcon(), size: 14, color: _statusColor()),
                          const SizedBox(width: 6),
                          Text(
                            _statusLabel(),
                            style: TextStyle(
                              fontSize: 12,
                              color: _statusColor(),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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
                    if (daysUntil >= 0)
                      Text(
                        daysUntil == 0 ? 'Today' : '$daysUntil days away',
                        style: TextStyle(
                          fontSize: 12,
                          color: daysUntil <= 3 ? Colors.red.shade400 : AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                if (event.location != null) ...[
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
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: onViewDetails,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.governmentBlue,
                      side: BorderSide(color: AppColors.governmentBlue.withOpacity(0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('View Details', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
