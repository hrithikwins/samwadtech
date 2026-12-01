import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';

class GivingProfileView extends StatelessWidget {
  const GivingProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DharmaAppBar(title: 'Giving Journey'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildJourneyHero(),
            const SizedBox(height: 32),
            Text('Legacy Milestones', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
            const SizedBox(height: 16),
            _buildMilestoneTimeline(),
            const SizedBox(height: 32),
            Text('Supported Institutions', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
            const SizedBox(height: 16),
            _buildInstitutionGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildJourneyHero() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.governmentBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.templeGold,
            child: Icon(Icons.person_rounded, size: 40, color: AppColors.governmentBlue),
          ),
          const SizedBox(height: 16),
          Text('Your Giving Legacy', style: AppTheme.headlineStyle.copyWith(color: Colors.white, fontSize: 22)),
          const SizedBox(height: 8),
          Text('Supporting Dharma since Oct 2021', style: AppTheme.labelStyle.copyWith(color: Colors.white70)),
          const SizedBox(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _HeroStat('3.2 Years', 'Journey'),
              _HeroStat('12', 'Missions'),
              _HeroStat('4', 'Causes'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneTimeline() {
    final milestones = [
      {'title': 'First Seva', 'desc': 'Kashi Annadanam', 'date': 'Oct 2021', 'icon': Icons.stars},
      {'title': '100 Meals Goal', 'desc': 'Impact Milestone', 'date': 'Mar 2022', 'icon': Icons.check_circle},
      {'title': 'Dharma Patron', 'desc': 'Recognition Tier', 'date': 'Jan 2023', 'icon': Icons.workspace_premium},
    ];

    return Column(
      children: milestones.map((m) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [
            Column(
              children: [
                Icon(m['icon'] as IconData, color: AppColors.templeGold),
                Container(width: 2, height: 40, color: AppColors.warmWhite),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DharmaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m['title'] as String, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold)),
                    Text(m['desc'] as String, style: AppTheme.captionStyle),
                    const SizedBox(height: 4),
                    Text(m['date'] as String, style: AppTheme.captionStyle.copyWith(fontSize: 10, color: AppColors.templeGold)),
                  ],
                ),
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildInstitutionGrid() {
    final orgs = ['ISKCON Mumbai', 'Ram Mandir', 'Kanchi Matha', 'Gau Sewa Dham'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 3,
      ),
      itemCount: orgs.length,
      itemBuilder: (context, index) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(orgs[index], style: AppTheme.captionStyle.copyWith(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;
  const _HeroStat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTheme.headlineStyle.copyWith(color: Colors.white, fontSize: 18)),
        Text(label, style: AppTheme.labelStyle.copyWith(color: Colors.white70, fontSize: 10)),
      ],
    );
  }
}
