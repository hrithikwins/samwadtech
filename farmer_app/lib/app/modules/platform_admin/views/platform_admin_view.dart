import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/platform_admin_controller.dart';

class PlatformAdminView extends GetView<PlatformAdminController> {
  const PlatformAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Scholar Console'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'PEER REVIEW QUEUE',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Verify and validate proposed corrections to the Mandir Registry.',
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 40),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CupertinoActivityIndicator());
                    }
                    return Column(
                      children:
                          controller.reviews.asMap().entries.map((entry) {
                            final index = entry.key;
                            final review = entry.value;
                            return FadeInEntrance(
                              delay: Duration(milliseconds: 100 * index),
                              child: DharmaCard(
                                margin: const EdgeInsets.only(bottom: 24),
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'FIELD: ${review['field']}',
                                          style: AppTheme.dataStyle.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'by ${review['user']}',
                                          style: AppTheme.dataStyle,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Proposed Correction:',
                                      style: AppTheme.labelStyle.copyWith(
                                        fontSize: 10,
                                      ),
                                    ),
                                    Text(
                                      review['value'],
                                      style: AppTheme.headlineStyle.copyWith(
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Row(
                                      children: [
                                        _buildVoteButton(
                                          CupertinoIcons.hand_thumbsup,
                                          'Upvote',
                                          AppColors.libertyGreen,
                                          () => controller.vote(
                                            review['id'],
                                            true,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        _buildVoteButton(
                                          CupertinoIcons.hand_thumbsdown,
                                          'Downvote',
                                          CupertinoColors.systemRed,
                                          () => controller.vote(
                                            review['id'],
                                            false,
                                          ),
                                        ),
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

  Widget _buildVoteButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
