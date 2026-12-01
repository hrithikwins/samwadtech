import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';
import '../../core/widgets/fade_in_entrance.dart';
import '../../core/widgets/dharma_card.dart';

class ShastraLibraryView extends StatelessWidget {
  const ShastraLibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'shastra_library'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: _buildDarshanaSection('shad_darshana'.tr, [
                      'nyaya'.tr,
                      'yoga'.tr,
                      'vaisheshika'.tr,
                      'mimansa'.tr,
                      'sankhya'.tr,
                      'vedanta'.tr,
                    ]),
                  ),
                  const SizedBox(height: 48),
                  FadeInEntrance(
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      'sacred_texts'.tr,
                      style: AppTheme.headlineStyle.copyWith(fontSize: 24),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTextList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDarshanaSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTheme.goldLabelStyle.copyWith(
            letterSpacing: 2,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items.map((item) => _buildChip(item)).toList(),
        ),
      ],
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: AppColors.heritageBrownLight.withOpacity(0.2),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.heritageBrown.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTheme.labelStyle.copyWith(
          color: AppColors.heritageBrown,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTextList() {
    final texts = [
      {'title': 'Bhagavad Gita', 'author': 'Vyasa', 'category': 'Smriti'},
      {'title': 'Yoga Sutras', 'author': 'Patanjali', 'category': 'Darshana'},
      {'title': 'Rigveda', 'author': 'Ancient Rishis', 'category': 'Shruti'},
    ];

    return Column(
      children:
          texts.asMap().entries.map((entry) {
            final index = entry.key;
            final text = entry.value;
            return FadeInEntrance(
              delay: Duration(milliseconds: 300 + (index * 100)),
              child: DharmaCard(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.warmWhite,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        CupertinoIcons.book,
                        color: AppColors.templeGold,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            text['title']!,
                            style: AppTheme.headlineStyle.copyWith(
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            '${text['author']} • ${text['category']}',
                            style: AppTheme.labelStyle.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      CupertinoIcons.cloud_download,
                      color: AppColors.heritageBrownLight,
                      size: 20,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }
}
