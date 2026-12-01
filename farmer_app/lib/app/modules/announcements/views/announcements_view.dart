import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/announcements_controller.dart';

class AnnouncementsView extends GetView<AnnouncementsController> {
  const AnnouncementsView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'announcements'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'SACRED BROADCASTS',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CupertinoActivityIndicator());
                    }
                    return Column(
                      children:
                          controller.announcements.asMap().entries.map((entry) {
                            final index = entry.key;
                            final post = entry.value;
                            return FadeInEntrance(
                              delay: Duration(milliseconds: 150 * index),
                              child: DharmaCard(
                                margin: const EdgeInsets.only(bottom: 32),
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'INSTITUTIONAL FEED',
                                          style: AppTheme.labelStyle.copyWith(
                                            fontSize: 10,
                                            letterSpacing: 2,
                                          ),
                                        ),
                                        Text(
                                          post['publishedAt']
                                              .toString()
                                              .split('T')[0],
                                          style: AppTheme.dataStyle,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      post['title'],
                                      style: AppTheme.headlineStyle.copyWith(
                                        fontSize: 22,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      post['content'],
                                      style: AppTheme.bodyStyle,
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        const Icon(
                                          CupertinoIcons.share,
                                          size: 16,
                                          color: AppColors.heritageBrownLight,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Share',
                                          style: AppTheme.labelStyle,
                                        ),
                                        const Spacer(),
                                        const Icon(
                                          CupertinoIcons.eye,
                                          size: 16,
                                          color: AppColors.heritageBrownLight,
                                        ),
                                        const SizedBox(width: 4),
                                        Text('1.2k', style: AppTheme.dataStyle),
                                      ],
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
}
