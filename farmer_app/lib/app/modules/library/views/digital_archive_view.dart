import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/repositories/archive_repository.dart';

class DigitalArchiveView extends StatelessWidget {
  const DigitalArchiveView({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ArchiveRepository();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Digital Archive'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'CIVILIZATIONAL CONTINUITY',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Preserving sacred audio, manuscripts, and ritual transcripts for future generations.',
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 40),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: repository.getArchiveItems(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CupertinoActivityIndicator());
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
                                  margin: const EdgeInsets.only(bottom: 24),
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            CupertinoIcons.mic_fill,
                                            color: AppColors.templeGold,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            item['type'],
                                            style: AppTheme.dataStyle,
                                          ),
                                          const Spacer(),
                                          Text(
                                            item['temple'],
                                            style: AppTheme.labelStyle.copyWith(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Ritual Transcription',
                                        style: AppTheme.headlineStyle.copyWith(
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        item['transcript'],
                                        style: AppTheme.bodyStyle.copyWith(
                                          fontSize: 13,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      CupertinoButton(
                                        padding: EdgeInsets.zero,
                                        onPressed: () {},
                                        child: Row(
                                          children: [
                                            const Icon(
                                              CupertinoIcons.play_circle,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Listen to Recording',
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
}
