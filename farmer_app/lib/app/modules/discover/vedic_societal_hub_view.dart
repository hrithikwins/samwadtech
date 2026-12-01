import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';
import '../../data/services/database_service.dart';

class VedicSocietalHubView extends StatelessWidget {
  const VedicSocietalHubView({super.key});

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService.to;

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Societal Hub'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'civilizational_ecosystem'.tr.toUpperCase(),
                    style: AppTheme.labelStyle.copyWith(
                      letterSpacing: 3,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('hub_description'.tr, style: AppTheme.bodyStyle),
                  const SizedBox(height: 64),
                  _buildSectionHeader('curated_categories'.tr.toUpperCase()),
                  _buildCategoryGrid(),
                  const SizedBox(height: 64),
                  _buildSectionHeader('featured_offerings'.tr.toUpperCase()),
                  FutureBuilder<Result>(
                    future: db.crudGet('societal_hub_catalog', limit: 5),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CupertinoActivityIndicator(),
                        );
                      }
                      final items = snapshot.hasData ? snapshot.data!.toList() : <DbRow>[];
                      return Column(
                        children:
                            items.asMap().entries.map((entry) {
                              final item = entry.value;
                              return _buildItemCard(
                                (item['item_name'] ?? item[0] ?? '').toString(),
                                (item['item_category'] ?? item[1] ?? '').toString(),
                                (item['base_price'] ?? item[2] ?? '').toString(),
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

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Text(
        title,
        style: AppTheme.labelStyle.copyWith(
          letterSpacing: 2,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final cats = [
      {'name': 'Commerce', 'icon': CupertinoIcons.bag},
      {'name': 'Wellness', 'icon': CupertinoIcons.heart_circle},
      {'name': 'Travel', 'icon': CupertinoIcons.airplane},
    ];

    return Column(
      children:
          cats
              .map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    children: [
                      Icon(
                        c['icon'] as IconData,
                        color: AppColors.governmentBlue,
                        size: 24,
                      ),
                      const SizedBox(width: 20),
                      Text(
                        c['name'] as String,
                        style: AppTheme.subheadingStyle.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
    );
  }

  Widget _buildItemCard(String name, String category, String price) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTheme.bodyStyle.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(category, style: AppTheme.captionStyle),
              ],
            ),
          ),
          Text(
            '₹$price',
            style: AppTheme.bodyStyle.copyWith(
              color: AppColors.governmentBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
