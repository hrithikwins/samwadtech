import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../routes/app_pages.dart';
import '../controllers/explore_listings_controller.dart';

class ExploreListingsView extends GetView<ExploreListingsController> {
  const ExploreListingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'explore'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DharmaSearchBar(
                    onChanged: (val) => controller.searchQuery.value = val,
                    hintText: 'search_placeholder'.tr,
                  ),
                  const SizedBox(height: 48),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CupertinoActivityIndicator());
                    }

                    final filtered = controller.filteredTemples;
                    return Column(
                      children:
                          filtered.map((temple) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 56),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Get.toNamed(
                                  Routes.LISTING_DETAILS,
                                  arguments: temple['uid'],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          temple['imageUrl'],
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      temple['name'],
                                      style: AppTheme.subheadingStyle,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${temple['city']}, ${temple['state']}',
                                      style: AppTheme.labelStyle.copyWith(fontSize: 14),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      temple['description'],
                                      style: AppTheme.bodyStyle.copyWith(
                                        color: AppColors.charcoal.withOpacity(0.7),
                                        fontSize: 16,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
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
