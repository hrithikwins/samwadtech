import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/stay_controller.dart';

class StayListView extends StatelessWidget {
  const StayListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StayController());

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'stays'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'SACRED ACCOMMODATION',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeInEntrance(
                    delay: const Duration(milliseconds: 100),
                    child: Text(
                      'Verified ashrams and dharamshalas for a mindful pilgrimage experience.',
                      style: AppTheme.bodyStyle,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CupertinoActivityIndicator());
                    }
                    return Column(
                      children:
                          controller.stays.asMap().entries.map((entry) {
                            final index = entry.key;
                            final stay = entry.value;
                            return FadeInEntrance(
                              delay: Duration(milliseconds: 100 * index),
                              child: DharmaCard(
                                margin: const EdgeInsets.only(bottom: 24),
                                padding: EdgeInsets.zero,
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(2),
                                        topRight: Radius.circular(2),
                                      ),
                                      child: Image.network(
                                        stay['imageUrl'],
                                        height: 160,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      stay['name'],
                                                      style: AppTheme
                                                          .headlineStyle
                                                          .copyWith(
                                                            fontSize: 20,
                                                          ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    const Icon(
                                                      CupertinoIcons
                                                          .checkmark_seal_fill,
                                                      color:
                                                          AppColors
                                                              .libertyGreen,
                                                      size: 16,
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  stay['description'],
                                                  style: AppTheme.bodyStyle
                                                      .copyWith(fontSize: 12),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  '₹${stay['price']} / Night',
                                                  style: AppTheme.goldLabelStyle
                                                      .copyWith(fontSize: 14),
                                                ),
                                              ],
                                            ),
                                          ),
                                          CupertinoButton(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                            ),
                                            color: AppColors.governmentBlue,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            onPressed:
                                                () => controller.bookStay(
                                                  stay['id'],
                                                ),
                                            child: const Text(
                                              'Book',
                                              style: TextStyle(
                                                color: AppColors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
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
}
