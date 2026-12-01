import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons, IconData;
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';

class ExperienceListView extends StatelessWidget {
  const ExperienceListView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Sacred Experiences'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'DIGITAL TWINS & VR',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildExperienceCard(
                    'Kashi Vishwanath 3D',
                    'Explore the sacred corridors in high-fidelity 3D.',
                    Icons.view_in_ar_rounded,
                    0,
                  ),
                  _buildExperienceCard(
                    'Ganga Aarti 360°',
                    'Immersive 360-degree view of the evening ritual.',
                    Icons.vrpano_rounded,
                    1,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceCard(String title, String desc, IconData icon, int index) {
    return FadeInEntrance(
      delay: Duration(milliseconds: 150 * index),
      child: DharmaCard(
        margin: const EdgeInsets.only(bottom: 32),
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                gradient: LinearGradient(
                  colors: [AppColors.governmentBlue, Color(0xFF2E1A7A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Icon(icon, size: 64, color: AppColors.templeGold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
                  const SizedBox(height: 8),
                  Text(desc, style: AppTheme.bodyStyle),
                  const SizedBox(height: 24),
                  CupertinoButton(
                    color: AppColors.governmentBlue,
                    onPressed: () => Get.snackbar('Experience Launch', 'Redirecting to WebVR Portal...'),
                    child: const Text('Enter VR Twin', style: TextStyle(color: AppColors.white)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
