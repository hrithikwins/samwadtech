import 'package:flutter/cupertino.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/cinematic_app_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';

class VolunteerLeaderboardView extends StatelessWidget {
  const VolunteerLeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    // Refocused leaderboard data
    final topSevaks = [
      {'name': 'Rahul Sharma', 'score': 98, 'impact': '500+ Meals', 'role': 'Mentor'},
      {'name': 'Priya Patel', 'score': 95, 'impact': '200+ Pilgrims', 'role': 'Team Lead'},
      {'name': 'Amit Kumar', 'score': 92, 'impact': '50+ Events', 'role': 'Coordinator'},
      {'name': 'Sneha Singh', 'score': 88, 'impact': '100+ Hours', 'role': 'Senior Volunteer'},
      {'name': 'Vikram Rao', 'score': 85, 'impact': '20+ Courses', 'role': 'Senior Volunteer'},
    ];

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Seva Excellence'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'RECOGNIZING SERVICE & IMPACT',
                    style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Based on consistency, leadership, and community impact.',
                    style: AppTheme.labelStyle,
                  ),
                  const SizedBox(height: 24),
                  Column(
                    children: topSevaks.asMap().entries.map((entry) {
                      final index = entry.key;
                      final v = entry.value;
                      return DharmaCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: index < 3 ? AppColors.templeGold.withOpacity(0.1) : AppColors.warmWhite,
                              ),
                              child: Text(
                                '${index + 1}',
                                style: AppTheme.headlineStyle.copyWith(
                                  fontSize: 16,
                                  color: index < 3 ? AppColors.templeGold : AppColors.heritageBrownLight,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(v['name'].toString(), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                                  Text('${v['role']} • ${v['impact']}', style: AppTheme.labelStyle.copyWith(fontSize: 10)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${v['score']}', style: AppTheme.headlineStyle.copyWith(fontSize: 18, color: AppColors.governmentBlue)),
                                const Text('Seva Score', style: TextStyle(fontSize: 8)),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  DharmaCard(
                    padding: const EdgeInsets.all(16),
                    color: AppColors.warmWhite,
                    child: Row(
                      children: [
                        const Icon(CupertinoIcons.info_circle, size: 16, color: AppColors.heritageBrownLight),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Seva Score is a holistic measure of your dedication, community building, and verified service impact.',
                            style: AppTheme.labelStyle.copyWith(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
