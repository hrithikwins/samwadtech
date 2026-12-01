import 'package:flutter/cupertino.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_contracts.dart';

class SevaIdentityCard extends StatelessWidget {
  final VolunteerSummary summary;
  final VolunteerIdentity identity;

  const SevaIdentityCard({
    super.key,
    required this.summary,
    required this.identity,
  });

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(24),
      color: AppColors.governmentBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    identity.sevaName ?? 'SEVAK',
                    style: AppTheme.goldLabelStyle.copyWith(
                      color: AppColors.templeGold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    identity.currentRole.title.toUpperCase(),
                    style: AppTheme.headlineStyle.copyWith(
                      color: AppColors.white,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white,
                ),
                child: const Icon(
                  CupertinoIcons.infinite,
                  color: AppColors.governmentBlue,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat('HOURS', summary.totalHours.toString()),
              _buildStat('ORGS', summary.organizationsCount.toString()),
              _buildStat('LEVEL', identity.currentRole.rank.toString()),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (identity.currentRole.rank / 7).clamp(0, 1),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.templeGold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            summary.recentMilestone != null
                ? 'Next Milestone: ${summary.recentMilestone}'
                : 'Your seva journey is beginning...',
            style: AppTheme.labelStyle.copyWith(
              color: AppColors.white.withOpacity(0.7),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelStyle.copyWith(
            color: AppColors.white.withOpacity(0.6),
            fontSize: 10,
          ),
        ),
        Text(
          value,
          style: AppTheme.headlineStyle.copyWith(
            color: AppColors.white,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}
