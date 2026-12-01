import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/satsang_controller.dart';

class SatsangListView extends StatelessWidget {
  const SatsangListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SatsangController());

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Satsang Discourses'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'TRADITIONAL TEACHINGS',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CupertinoActivityIndicator());
                    }
                    return Column(
                      children:
                          controller.satsangs.asMap().entries.map((entry) {
                            final index = entry.key;
                            final satsang = entry.value;
                            return FadeInEntrance(
                              delay: Duration(milliseconds: 100 * index),
                              child: DharmaCard(
                                margin: const EdgeInsets.only(bottom: 24),
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${satsang['date']} • ${satsang['time']}',
                                          style: AppTheme.dataStyle,
                                        ),
                                        _buildStatusBadge(satsang['status']),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      satsang['title'],
                                      style: AppTheme.headlineStyle.copyWith(
                                        fontSize: 22,
                                      ),
                                    ),
                                    Text(
                                      'by ${satsang['speaker']}',
                                      style: AppTheme.goldLabelStyle.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      satsang['description'],
                                      style: AppTheme.bodyStyle,
                                    ),
                                    const SizedBox(height: 24),
                                    CupertinoButton(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                      ),
                                      color: AppColors.governmentBlue,
                                      onPressed:
                                          () => controller.joinSatsang(
                                            satsang['id'],
                                          ),
                                      child: const Text(
                                        'Join Discourse',
                                        style: TextStyle(
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final isUpcoming = status == 'UPCOMING';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:
            isUpcoming
                ? AppColors.templeGold.withOpacity(0.1)
                : AppColors.libertyGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: AppTheme.labelStyle.copyWith(
          color: isUpcoming ? AppColors.templeGold : AppColors.libertyGreen,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
