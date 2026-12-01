import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/services/database_service.dart';

class AudioLibraryView extends StatelessWidget {
  const AudioLibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService.to;

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Audio Library'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'HI-FI RITUAL AUDIO',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<Result>(
                    future: db.crudGet('media_assets', queryParams: {'media_type': 'audio'}, limit: 10),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CupertinoActivityIndicator(),
                        );
                      }
                      final tracks = snapshot.hasData ? snapshot.data!.toList() : <DbRow>[];
                      return Column(
                        children:
                            tracks.asMap().entries.map((entry) {
                              final index = entry.key;
                              final track = entry.value;
                              return FadeInEntrance(
                                delay: Duration(milliseconds: 100 * index),
                                child: DharmaCard(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        CupertinoIcons.play_circle_fill,
                                        color: AppColors.templeGold,
                                        size: 32,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Ritual Recording ${track['entity_id'] ?? track[1]}',
                                              style: AppTheme.bodyStyle
                                                  .copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            Text(
                                              (track['entity_type'] ?? track[2] ?? '').toString(),
                                              style: AppTheme.dataStyle,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        CupertinoIcons.heart,
                                        size: 16,
                                        color: AppColors.heritageBrownLight,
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
