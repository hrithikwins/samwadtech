import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/services/notification_service.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    final service = Get.find<NotificationService>();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Sacred Alerts'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Obx(
                () => Column(
                  children:
                      service.notifications.asMap().entries.map((entry) {
                        final index = entry.key;
                        final note = entry.value;
                        return FadeInEntrance(
                          delay: Duration(milliseconds: 100 * index),
                          child: DharmaCard(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                _buildTypeIcon(note['type']),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        note['title'],
                                        style: AppTheme.bodyStyle.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        note['body'],
                                        style: AppTheme.labelStyle.copyWith(
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(note['time'], style: AppTheme.dataStyle),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeIcon(String type) {
    IconData icon;
    Color color;
    switch (type) {
      case 'RITUAL':
        icon = CupertinoIcons.sparkles;
        color = AppColors.templeGold;
        break;
      case 'BOOKING':
        icon = CupertinoIcons.calendar;
        color = AppColors.governmentBlue;
        break;
      default:
        icon = CupertinoIcons.bell;
        color = AppColors.heritageBrown;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}
