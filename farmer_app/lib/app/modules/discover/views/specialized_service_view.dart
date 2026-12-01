import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/discover_controller.dart';

class SpecializedServiceListView extends StatelessWidget {
  final String serviceType; // YOGA, AYURVEDA
  const SpecializedServiceListView({super.key, required this.serviceType});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DiscoverController>();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: serviceType.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'TRADITIONAL WELLNESS',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildServiceList(controller),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceList(DiscoverController controller) {
    // In a real app, controller would filter by serviceType
    return Column(
      children: [
        FadeInEntrance(
          child: DharmaCard(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.governmentBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      serviceType.isNotEmpty ? serviceType[0].toUpperCase() : 'S',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.governmentBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Acharya Vimal',
                        style: AppTheme.headlineStyle.copyWith(fontSize: 18),
                      ),
                      Text(
                        'Expertise: Vedic $serviceType',
                        style: AppTheme.labelStyle,
                      ),
                      Text('Location: Varanasi', style: AppTheme.dataStyle),
                    ],
                  ),
                ),
                const Icon(
                  CupertinoIcons.chevron_right,
                  color: AppColors.heritageBrownLight,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
