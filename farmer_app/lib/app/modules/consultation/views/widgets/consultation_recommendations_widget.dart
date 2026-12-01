import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/consultation/consultation_models.dart';

class ConsultationRecommendationsWidget extends StatelessWidget {
  final List<ConsultationRecommendation> recommendations;

  const ConsultationRecommendationsWidget({
    super.key,
    required this.recommendations,
  });

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RECOMMENDATIONS', style: AppTheme.goldLabelStyle),
          const SizedBox(height: 12),
          Column(
            children: recommendations
                .map((r) => _buildRecommendationItem(r))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(ConsultationRecommendation r) {
    Color tagColor = AppColors.governmentBlue;
    IconData icon = Icons.star;

    if (r.tag.toLowerCase() == 'important') {
      tagColor = Colors.red.shade700;
      icon = Icons.warning_amber_rounded;
    } else if (r.tag.toLowerCase() == 'follow_up') {
      tagColor = AppColors.heritageBrown;
      icon = Icons.event;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tagColor.withOpacity(0.05),
        border: Border(left: BorderSide(color: tagColor, width: 4)),
        borderRadius: const BorderRadius.only(
            topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: tagColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.tag.toUpperCase(),
                    style: TextStyle(
                        color: tagColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(r.content,
                    style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
