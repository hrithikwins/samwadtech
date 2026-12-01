import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics_service.dart';
import '../../../core/widgets/dharma_nav_bar.dart';
import '../../farmer_home/views/farmer_home_view.dart';
import '../../farmer_market/views/farmer_market_view.dart';
import '../../farmer_plots/views/farmer_plots_view.dart';
import '../../farmer_community/views/farmer_community_view.dart';
import '../../farmer_passport/views/farmer_passport_view.dart';
import '../controllers/root_controller.dart';

class RootView extends GetView<RootController> {
  const RootView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        key: controller.scaffoldKey,
        backgroundColor: AppColors.cream,
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: const [
            FarmerHomeView(),
            FarmerMarketView(),
            FarmerPlotsView(),
            FarmerCommunityView(),
            FarmerPassportView(),
          ],
        ),
        bottomNavigationBar: DharmaNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: (idx) {
            HapticsService.selection();
            controller.changeIndex(idx);
          },
          items: const [
            DharmaNavBarItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'दैनिक',
            ),
            DharmaNavBarItem(
              icon: Icons.storefront_outlined,
              activeIcon: Icons.storefront_rounded,
              label: 'मंडी',
            ),
            DharmaNavBarItem(
              icon: Icons.landscape_outlined,
              activeIcon: Icons.landscape_rounded,
              label: 'खेत',
            ),
            DharmaNavBarItem(
              icon: Icons.groups_outlined,
              activeIcon: Icons.groups_rounded,
              label: 'समुदाय',
            ),
            DharmaNavBarItem(
              icon: Icons.badge_outlined,
              activeIcon: Icons.badge_rounded,
              label: 'पहचान',
            ),
          ],
        ),
      ),
    );
  }
}
