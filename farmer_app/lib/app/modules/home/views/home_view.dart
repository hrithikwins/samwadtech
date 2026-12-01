import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../controllers/home_controller.dart';
import 'widgets/next_best_action_widget.dart';
import 'widgets/journey_snapshot_widget.dart';
import 'widgets/nearby_dharma_widget.dart';
import 'widgets/upcoming_activity_widget.dart';
import 'widgets/dharma_feed_widget.dart';
import 'widgets/seasonal_dharma_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.horizontalPadding,
                8,
                AppSpacing.horizontalPadding,
                4,
              ),
              child: DharmaSearchBar(
                onTap: () => Get.toNamed('/search'),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const SkeletonDashboard();
                }

                final agg = controller.aggregate.value;
                if (agg == null) {
                  return const Center(child: Text('Failed to load data'));
                }

                return RefreshIndicator(
                  onRefresh: controller.fetchHomeData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.horizontalPadding,
                      8,
                      AppSpacing.horizontalPadding,
                      120,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SeasonalDharmaWidget(seasonal: agg.seasonalDharma),
                        NextBestActionWidget(recommendations: agg.recommendations),
                        JourneySnapshotWidget(snapshot: agg.snapshot),
                        UpcomingActivityWidget(activities: agg.upcomingActivities),
                        NearbyDharmaWidget(entities: agg.nearbyEntities),
                        DharmaFeedWidget(feedItems: agg.dharmaFeed),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
