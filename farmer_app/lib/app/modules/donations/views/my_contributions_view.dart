import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/donations_controller.dart';

class MyContributionsView extends GetView<DonationsController> {
  const MyContributionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DharmaAppBar(title: 'My Dharmic Impact'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLegacySummary(),
            const SizedBox(height: 32),
            Text('Collective Outcomes', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
            const SizedBox(height: 16),
            _buildOutcomeCards(),
            const SizedBox(height: 32),
            Text('Recognition & Tiers', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
            const SizedBox(height: 16),
            _buildRecognitionCard(),
            const SizedBox(height: 32),
            Text('Giving History', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
            const SizedBox(height: 16),
            _buildHistoryList(),
          ],
        ),
      ),
    );
  }

  Widget _buildLegacySummary() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.governmentBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'LIFETIME IMPACT'.tr.toUpperCase(),
            style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 10),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryStat('250+', 'Lives Impacted'),
              _buildSummaryStat('12.5k', 'Seva Value'),
              _buildSummaryStat('3', 'Years Active'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: AppTheme.headlineStyle.copyWith(color: Colors.white, fontSize: 28)),
        const SizedBox(height: 4),
        Text(label, style: AppTheme.labelStyle.copyWith(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget _buildOutcomeCards() {
    return Row(
      children: [
        Expanded(
          child: _buildOutcomeCard(Icons.restaurant_rounded, '120 Meals', 'Annadanam'),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildOutcomeCard(Icons.school_rounded, '2 Students', 'Education'),
        ),
      ],
    );
  }

  Widget _buildOutcomeCard(IconData icon, String value, String category) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.templeGold),
          const SizedBox(height: 12),
          Text(value, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold)),
          Text(category, style: AppTheme.captionStyle),
        ],
      ),
    );
  }

  Widget _buildRecognitionCard() {
    return DharmaCard(
      child: Row(
        children: [
          const Icon(Icons.stars_rounded, color: AppColors.templeGold, size: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dharma Patron', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 4),
                Text('Your consistent support sustains civilizational roots across 3 institutions.', style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    final history = [
      {'title': 'Annadanam Seva', 'org': 'ISKCON Mumbai', 'impact': '10 Meals Served', 'date': 'Oct 12, 2024'},
      {'title': 'Temple Construction', 'org': 'Ram Mandir Ayodhya', 'impact': '10 Bricks Sourced', 'date': 'Sep 25, 2024'},
      {'title': 'Vedic Education', 'org': 'Kanchi Matha', 'impact': 'Scholarship Contributed', 'date': 'Aug 15, 2024'},
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: history.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = history[index];
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.warmWhite),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['title']!, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${item['org']} • ${item['date']}', style: AppTheme.captionStyle),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.libertyGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item['impact']!,
                  style: TextStyle(color: AppColors.libertyGreen, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
