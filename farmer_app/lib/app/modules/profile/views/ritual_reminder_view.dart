import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/repositories/reminder_repository.dart';
import '../../../modules/auth/controllers/auth_controller.dart';

class RitualReminderView extends StatelessWidget {
  const RitualReminderView({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ReminderRepository();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Ritual Reminders'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'TITHI-BASED ALERTS',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Stay synchronized with the cosmic calendar and your personal vows.',
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 40),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: repository.getUserReminders(Get.find<AuthController>().currentUserId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CupertinoActivityIndicator(),
                        );
                      }
                      final items = snapshot.data ?? [];
                      return Column(
                        children:
                            items.asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;
                              return FadeInEntrance(
                                delay: Duration(milliseconds: 100 * index),
                                child: DharmaCard(
                                  margin: const EdgeInsets.only(bottom: 24),
                                  padding: const EdgeInsets.all(24),
                                  child: Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['date'],
                                            style: AppTheme.dataStyle,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item['name'],
                                            style: AppTheme.headlineStyle
                                                .copyWith(fontSize: 20),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            item['desc'],
                                            style: AppTheme.bodyStyle.copyWith(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      const Icon(
                                        CupertinoIcons.bell_fill,
                                        color: AppColors.templeGold,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                      );
                    },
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
