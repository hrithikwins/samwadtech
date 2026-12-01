import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/repositories/chronicle_repository.dart';

class ChronicleListView extends StatelessWidget {
  const ChronicleListView({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ChronicleRepository();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Sacred Chronicles'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'SUCCESS STORIES',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Celebrating the unions and service milestones within our community.',
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 40),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: repository.getSuccessStories(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CupertinoActivityIndicator(),
                        );
                      }
                      final items = snapshot.data ?? [];
                      return Column(
                        children:
                            items.asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;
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
                                        item['imageUrl'],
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
                                            Text(
                                              item['title'],
                                              style: AppTheme.headlineStyle
                                                  .copyWith(fontSize: 22),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              item['summary'],
                                              style: AppTheme.bodyStyle,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              '- ${item['user']}',
                                              style: AppTheme.goldLabelStyle
                                                  .copyWith(fontSize: 12),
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
}
