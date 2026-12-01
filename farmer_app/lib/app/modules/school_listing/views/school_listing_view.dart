import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/school_listing_controller.dart';

class SchoolListingView extends GetView<SchoolListingController> {
  const SchoolListingView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Gurukuls'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'TRADITIONAL EDUCATION',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Supporting the centers of Vedic learning and scriptural mastery.',
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 40),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CupertinoActivityIndicator());
                    }
                    return Column(
                      children:
                          controller.schools.asMap().entries.map((entry) {
                            final index = entry.key;
                            final school = entry.value;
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
                                          'ESTABLISHED TRADITION',
                                          style: AppTheme.dataStyle,
                                        ),
                                        const Icon(
                                          CupertinoIcons.book_fill,
                                          color: AppColors.templeGold,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      school['name'],
                                      style: AppTheme.headlineStyle.copyWith(
                                        fontSize: 22,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      school['summary'],
                                      style: AppTheme.bodyStyle.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Wrap(
                                      spacing: 8,
                                      children:
                                          (school['subjects'] as List)
                                              .map((s) => _buildSubjectTag(s))
                                              .toList(),
                                    ),
                                    const SizedBox(height: 24),
                                    CupertinoButton(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                      ),
                                      color: AppColors.governmentBlue,
                                      onPressed:
                                          () => controller.sponsorStudent(
                                            school['id'],
                                          ),
                                      child: const Text(
                                        'Sponsor a Vidyarthi',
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

  Widget _buildSubjectTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AppTheme.dataStyle.copyWith(
          color: AppColors.heritageBrown,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
