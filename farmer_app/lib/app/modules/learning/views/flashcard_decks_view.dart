import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/co_presence_indicator.dart';
import '../controllers/flashcard_decks_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class FlashcardDecksView extends GetView<FlashcardDecksController> {
  const FlashcardDecksView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Flashcards', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        final items = controller.decks;
        if (items.isEmpty && controller.isLoading.value) return const SizedBox.shrink();
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const CoPresenceIndicator(pageKey: 'flashcards_list', itemLabel: 'deck'),
              const SizedBox(height: 16),
              if (items.isEmpty)
                _buildEmpty()
              else
                ...items.map((d) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _DeckCard(deck: d),
                  )),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            Icon(Icons.style, size: 64, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('No flashcard decks available', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _DeckCard extends StatelessWidget {
  final FlashcardDeck deck;
  const _DeckCard({required this.deck});

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/learning/flashcards/${deck.id}/review'),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.style, color: AppColors.governmentBlue, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deck.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.textPrimary)),
                if (deck.description != null && deck.description!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(deck.description!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                      child: Text('${deck.cardCount} cards', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.governmentBlue)),
                    ),
                    if (deck.dueCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: const Color(0xFFE85A25).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text('${deck.dueCount} due', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFFE85A25))),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        ],
      ),
    );
  }
}
