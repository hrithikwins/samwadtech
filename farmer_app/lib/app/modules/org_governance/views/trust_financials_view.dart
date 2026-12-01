import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/services/database_service.dart';

class TrustFinancialsView extends StatelessWidget {
  const TrustFinancialsView({super.key});

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService.to;

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Trust Financials'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'FISCAL ACCOUNTABILITY',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FutureBuilder<Result>(
                    future: db.crudGet('economics_assets', limit: 10),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CupertinoActivityIndicator(),
                        );
                      }
                      final assets = snapshot.hasData ? snapshot.data!.toList() : <DbRow>[];
                      return Column(
                        children:
                            assets.asMap().entries.map((entry) {
                              final index = entry.key;
                              final asset = entry.value;
                              return FadeInEntrance(
                                delay: Duration(milliseconds: 100 * index),
                                child: DharmaCard(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(20),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            (asset['asset_type'] ?? asset[0] ?? '').toString(),
                                            style: AppTheme.bodyStyle.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            'Temple: ${asset['temple_uid'] ?? asset[2] ?? ''}',
                                            style: AppTheme.dataStyle,
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '₹${asset[1]}',
                                        style: AppTheme.headlineStyle.copyWith(
                                          fontSize: 18,
                                          color: AppColors.libertyGreen,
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
}
