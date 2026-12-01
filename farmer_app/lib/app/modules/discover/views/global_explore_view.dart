import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/repositories/global_temple_repository.dart';

class GlobalExploreView extends StatelessWidget {
  const GlobalExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = GlobalTempleRepository();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Global Dharma'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'DIASPORA & WORLD HERITAGE',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Exploring sacred sites beyond Bharat, from the mountains of Nepal to the forests of Bali.',
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 40),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: repository.getGlobalTemples(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CupertinoActivityIndicator());
                      }
                      final temples = snapshot.data ?? [];
                      return Column(
                        children:
                            temples.asMap().entries.map((entry) {
                              final index = entry.key;
                              final temple = entry.value;
                              return FadeInEntrance(
                                delay: Duration(milliseconds: 150 * index),
                                child: DharmaCard(
                                  margin: const EdgeInsets.only(bottom: 32),
                                  padding: EdgeInsets.zero,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Image.network(
                                        temple['imageUrl'],
                                        height: 180,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  temple['country'].toUpperCase(),
                                                  style: AppTheme.labelStyle
                                                      .copyWith(
                                                        fontSize: 10,
                                                        letterSpacing: 2,
                                                      ),
                                                ),
                                                _buildCurrencyBadge(
                                                  temple['currency'],
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              temple['name'],
                                              style: AppTheme.headlineStyle
                                                  .copyWith(fontSize: 22),
                                            ),
                                            Text(
                                              temple['region'],
                                              style: AppTheme.labelStyle,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyBadge(String currency) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.heritageBrownLight.withOpacity(0.2)),
      ),
      child: Text(
        currency,
        style: AppTheme.dataStyle.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.heritageBrown,
        ),
      ),
    );
  }
}
