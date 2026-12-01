import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';

class ImpactTimelineView extends StatelessWidget {
  const ImpactTimelineView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DharmaAppBar(title: 'Impact Timeline'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'OUTCOMES CREATED',
              style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 10),
            ),
            const SizedBox(height: 24),
            _buildTimelineItem(
              'Oct 12, 2024',
              '10 Meals Served',
              'Your support for Annadanam Seva directly fed 10 pilgrims in Mumbai.',
              Icons.restaurant_rounded,
            ),
            _buildTimelineItem(
              'Sep 25, 2024',
              '10 Bricks Sourced',
              'Your contribution helped source foundational materials for temple construction.',
              Icons.temple_hindu_rounded,
            ),
            _buildTimelineItem(
              'Aug 15, 2024',
              'Student Enrolled',
              'A student started their Vedic studies through your scholarship support.',
              Icons.school_rounded,
            ),
            _buildTimelineItem(
              'Jul 10, 2024',
              'Gau Seva Completed',
              'Specialized healthcare provided to 5 cows in the community gaushala.',
              Icons.pets_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String date, String title, String description, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.warmWhite,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.templeGold, size: 20),
              ),
              Container(width: 1, height: 80, color: AppColors.warmWhite),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: AppTheme.captionStyle.copyWith(fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(title, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                DharmaCard(
                  child: Text(description, style: AppTheme.bodyStyle.copyWith(fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
