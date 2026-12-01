import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';
import '../../core/widgets/fade_in_entrance.dart';
import '../../core/widgets/dharma_card.dart';

class PanchangView extends StatelessWidget {
  const PanchangView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'digital_panchang'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'COSMIC SYNCHRONIZATION',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Real-time Vedic time tracking for your location.',
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 40),
                  _buildPanchangRow('Tithi', 'Shukla Ekadashi', 0),
                  _buildPanchangRow('Nakshatra', 'Rohini', 1),
                  _buildPanchangRow('Yoga', 'Harshana', 2),
                  _buildPanchangRow('Karana', 'Vanija', 3),
                  _buildPanchangRow('Var', 'Ravivara (Sunday)', 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanchangRow(String label, String value, int index) {
    return FadeInEntrance(
      delay: Duration(milliseconds: 100 * index),
      child: DharmaCard(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: AppTheme.labelStyle.copyWith(
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTheme.headlineStyle.copyWith(
                    fontSize: 20,
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
            const Icon(
              CupertinoIcons.chevron_right,
              color: AppColors.heritageBrownLight,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
