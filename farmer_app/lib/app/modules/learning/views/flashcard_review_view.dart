import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/flashcard_review_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class FlashcardReviewView extends GetView<FlashcardReviewController> {
  const FlashcardReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(controller.isComplete ? 'Complete!' : controller.deck.title, style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit'))),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.cards.isEmpty) return const SizedBox.shrink();
        if (controller.isComplete) return _buildCompletion();
        return _buildReview();
      }),
    );
  }

  Widget _buildReview() {
    final card = controller.currentCard;
    if (card == null) {
      return Center(child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            Icon(Icons.style, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 12),
            const Text('No cards due', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: controller.progress,
              backgroundColor: const Color(0xFFEEEEEE),
              valueColor: const AlwaysStoppedAnimation(AppColors.governmentBlue),
              minHeight: 4,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('${controller.currentIndex.value + 1} / ${controller.cards.length}', style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
        ),
        const Spacer(),
        GestureDetector(
          onTap: controller.flip,
          child: DharmaCard(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(28),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: controller.isFlipped.value ? _buildBack(card) : _buildFront(card),
            ),
          ),
        ),
        const Spacer(),
        if (!controller.isFlipped.value)
          const Text('Tap the card to reveal', style: TextStyle(fontSize: 13, color: AppColors.textTertiary))
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(child: _ratingButton('Again', Colors.red.shade400, 0)),
                const SizedBox(width: 6),
                Expanded(child: _ratingButton('Hard', Colors.orange.shade400, 1)),
                const SizedBox(width: 6),
                Expanded(child: _ratingButton('Good', AppColors.governmentBlue, 2)),
                const SizedBox(width: 6),
                Expanded(child: _ratingButton('Easy', Colors.green.shade400, 3)),
              ],
            ),
          ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildFront(Flashcard card) {
    return Column(
      key: const ValueKey('front'),
      children: [
        if (card.frontIast != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(card.frontIast!, style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: AppColors.textTertiary)),
          ),
        Text(card.front, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 24, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildBack(Flashcard card) {
    return Column(
      key: const ValueKey('back'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(card.back, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20, color: AppColors.textPrimary)),
        if (card.backDetail != null) ...[
          const SizedBox(height: 12),
          Text(card.backDetail!, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
        ],
        if (card.associatedVerseId != null) ...[
          const SizedBox(height: 12),
          const Text('Related Verse', style: TextStyle(fontSize: 12, color: AppColors.textTertiary)),
        ],
      ],
    );
  }

  Widget _ratingButton(String label, Color color, int rating) {
    return DharmaCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      onTap: () => controller.rate(rating),
      child: Center(child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 13))),
    );
  }

  Widget _buildCompletion() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 80, color: Color(0xFF198754)),
            const SizedBox(height: 24),
            const Text('Session Complete!', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24, color: AppColors.textPrimary, fontFamily: 'Outfit')),
            const SizedBox(height: 16),
            _statRow('Cards Reviewed', '${controller.sessionCards}'),
            _statRow('Correct (3-4)', '${controller.sessionCorrect}'),
            _statRow('Needs Review', '${controller.sessionHard}'),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.governmentBlue, foregroundColor: Colors.white),
              child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
          const SizedBox(width: 16),
          Text(value, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
