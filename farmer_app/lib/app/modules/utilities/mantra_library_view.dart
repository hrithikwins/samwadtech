import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';
import '../../core/widgets/fade_in_entrance.dart';
import '../../core/widgets/dharma_card.dart';

class MantraLibraryView extends StatelessWidget {
  const MantraLibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'mantra_library'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  _buildMantraCard('Gayatri Mantra', 'Rigveda', 0),
                  _buildMantraCard('Maha Mrityunjaya', 'Yajurveda', 1),
                  _buildMantraCard('Shanti Mantra', 'Upanishads', 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMantraCard(String title, String source, int index) {
    return FadeInEntrance(
      delay: Duration(milliseconds: 100 * index),
      child: DharmaCard(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warmWhite,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.play_fill,
                color: AppColors.templeGold,
                size: 20,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.headlineStyle.copyWith(fontSize: 18),
                  ),
                  Text(
                    'Source: $source',
                    style: AppTheme.labelStyle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(
              CupertinoIcons.heart,
              color: AppColors.heritageBrownLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
