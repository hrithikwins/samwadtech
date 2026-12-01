import 'package:flutter/cupertino.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';

class LeaderboardView extends StatelessWidget {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Civilizational Leaderboard'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildRankItem(1, 'Pt. Ravi Shankar', '5400 XP'),
                  _buildRankItem(2, 'Aryan Sharma', '4200 XP'),
                  _buildRankItem(3, 'Mira Bai', '3800 XP'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankItem(int rank, String name, String xp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: rank == 1 ? AppColors.templeGold : AppColors.warmWhite,
        ),
      ),
      child: Row(
        children: [
          Text(
            '#$rank',
            style: AppTheme.headlineStyle.copyWith(
              fontSize: 24,
              color: rank == 1 ? AppColors.templeGold : AppColors.charcoal,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(child: Text(name, style: AppTheme.bodyStyle)),
          Text(xp, style: AppTheme.goldLabelStyle),
        ],
      ),
    );
  }
}
