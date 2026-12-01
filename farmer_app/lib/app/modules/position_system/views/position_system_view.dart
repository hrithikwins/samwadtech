import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/position_system_controller.dart';

class PositionSystemView extends GetView<PositionSystemController> {
  const PositionSystemView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Proximity Aware'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(child: _buildStatusCard()),
                  const SizedBox(height: 48),
                  Text(
                    'SACRED GEOGRAPHY',
                    style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                  ),
                  const SizedBox(height: 24),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CupertinoActivityIndicator());
                    }
                    return Column(
                      children:
                          controller.nearbyTemples.asMap().entries.map((entry) {
                            final index = entry.key;
                            final temple = entry.value;
                            return FadeInEntrance(
                              delay: Duration(milliseconds: 100 * index),
                              child: DharmaCard(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    const Icon(
                                      CupertinoIcons.location_solid,
                                      color: AppColors.governmentBlue,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            temple['name'],
                                            style: AppTheme.bodyStyle.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            temple['city'],
                                            style: AppTheme.dataStyle,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${(temple['distance'] / 1000).toStringAsFixed(1)} km',
                                      style: AppTheme.goldLabelStyle.copyWith(
                                        fontSize: 10,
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

  Widget _buildStatusCard() {
    return DharmaCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GEOFENCING ALERTS',
                  style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 1),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Notify me of sacred rituals when I am within 5km of a temple.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Obx(
            () => CupertinoSwitch(
              value: controller.isGeofencingEnabled.value,
              onChanged: (_) => controller.toggleGeofencing(),
              activeColor: AppColors.templeGold,
            ),
          ),
        ],
      ),
    );
  }
}
