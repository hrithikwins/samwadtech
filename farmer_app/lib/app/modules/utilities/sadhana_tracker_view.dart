import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';
import '../../core/widgets/fade_in_entrance.dart';
import '../../core/widgets/dharma_card.dart';
import 'sadhana_tracker_controller.dart';

class SadhanaTrackerView extends StatelessWidget {
  const SadhanaTrackerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SadhanaTrackerController());

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'sadhana_tracker'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(child: _buildHeader()),
                  const SizedBox(height: 32),
                  _buildQuickLog(controller),
                  const SizedBox(height: 40),
                  Text(
                    'RECENT DISCIPLINE',
                    style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                  ),
                  const SizedBox(height: 24),
                  _buildLogs(controller),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return DharmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(
            CupertinoIcons.infinite,
            color: AppColors.templeGold,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            'The path of Dharma is consistent discipline. Track your daily Japa, Swadhyaya, and Seva.',
            style: AppTheme.bodyStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLog(SadhanaTrackerController controller) {
    return Row(
      children: [
        Expanded(
          child: _buildLogButton(
            icon: CupertinoIcons.circle_grid_hex,
            label: 'Japa',
            onTap: () => controller.addLog('JAPA', 'Mantra Meditation', 108),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildLogButton(
            icon: CupertinoIcons.book,
            label: 'Study',
            onTap: () => controller.addLog('STUDY', 'Scriptural Study', 1),
          ),
        ),
      ],
    );
  }

  Widget _buildLogButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return DharmaCard(
      padding: const EdgeInsets.symmetric(vertical: 20),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: AppColors.governmentBlue),
          const SizedBox(height: 8),
          Text(label, style: AppTheme.labelStyle),
        ],
      ),
    );
  }

  Widget _buildLogs(SadhanaTrackerController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CupertinoActivityIndicator());
      }
      return Column(
        children:
            controller.logs.asMap().entries.map((entry) {
              final index = entry.key;
              final log = entry.value;
              return FadeInEntrance(
                delay: Duration(milliseconds: 100 * index),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.warmWhite, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.warmWhite,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          log['type'] == 'JAPA'
                              ? CupertinoIcons.circle_grid_hex
                              : CupertinoIcons.book,
                          size: 20,
                          color: AppColors.heritageBrown,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              log['name'],
                              style: AppTheme.bodyStyle.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(log['date'], style: AppTheme.dataStyle),
                          ],
                        ),
                      ),
                      Text(
                        'x${log['count']}',
                        style: AppTheme.headlineStyle.copyWith(
                          fontSize: 16,
                          color: AppColors.templeGold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
      );
    });
  }
}
