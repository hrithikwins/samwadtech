import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/travel_controller.dart';

class YatraListView extends StatelessWidget {
  const YatraListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TravelController());

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'tours'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'SACRED JOURNEYS',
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
                          controller.yatras.asMap().entries.map((entry) {
                            final index = entry.key;
                            final yatra = entry.value;
                            return FadeInEntrance(
                              delay: Duration(milliseconds: 150 * index),
                              child: DharmaCard(
                                margin: const EdgeInsets.only(bottom: 32),
                                padding: EdgeInsets.zero,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(2),
                                        topRight: Radius.circular(2),
                                      ),
                                      child: Image.network(
                                        yatra['imageUrl'],
                                        height: 200,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${yatra['duration']} DAYS',
                                                style: AppTheme.labelStyle
                                                    .copyWith(
                                                      fontSize: 10,
                                                      letterSpacing: 2,
                                                    ),
                                              ),
                                              Text(
                                                'From ${yatra['startCity']}',
                                                style: AppTheme.dataStyle,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            yatra['title'],
                                            style: AppTheme.headlineStyle
                                                .copyWith(fontSize: 24),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            yatra['description'],
                                            style: AppTheme.bodyStyle,
                                          ),
                                          const SizedBox(height: 24),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '₹${yatra['price']}',
                                                style: AppTheme.headlineStyle
                                                    .copyWith(
                                                      fontSize: 20,
                                                      color:
                                                          AppColors.templeGold,
                                                    ),
                                              ),
                                              CupertinoButton(
                                                color: AppColors.governmentBlue,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 24,
                                                    ),
                                                onPressed:
                                                    () => controller.bookYatra(
                                                      yatra['id'],
                                                    ),
                                                child: const Text(
                                                  'View Details',
                                                  style: TextStyle(
                                                    color: AppColors.white,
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
