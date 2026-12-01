import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show CircleAvatar;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';

class InstitutionFeedView extends StatelessWidget {
  const InstitutionFeedView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Spiritual Updates'),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildFeedPost(),
              childCount: 5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedPost() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.heritageBrown.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.warmWhite,
                child: Icon(CupertinoIcons.house_alt, size: 16),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kashi Vishwanath Trust',
                    style: AppTheme.headlineStyle.copyWith(fontSize: 16),
                  ),
                  Text(
                    '2 hours ago',
                    style: AppTheme.labelStyle.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Mahashivratri preparations are in full swing. Join us for the live stream tomorrow.',
            style: AppTheme.bodyStyle,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                CupertinoIcons.heart,
                size: 16,
                color: AppColors.heritageBrownLight,
              ),
              const SizedBox(width: 8),
              Text('1.2k', style: AppTheme.labelStyle),
              const SizedBox(width: 24),
              const Icon(
                CupertinoIcons.chat_bubble,
                size: 16,
                color: AppColors.heritageBrownLight,
              ),
              const SizedBox(width: 8),
              Text('45', style: AppTheme.labelStyle),
            ],
          ),
        ],
      ),
    );
  }
}
