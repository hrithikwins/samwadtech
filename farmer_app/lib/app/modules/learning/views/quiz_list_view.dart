import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../core/widgets/co_presence_indicator.dart';
import '../controllers/quiz_list_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class QuizListView extends GetView<QuizListController> {
  const QuizListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Quizzes', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        final items = controller.quizzes;
        if (items.isEmpty && controller.isLoading.value) return const SizedBox.shrink();
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const _SearchSection(),
              const SizedBox(height: 16),
              const CoPresenceIndicator(pageKey: 'quizzes_list', itemLabel: 'quiz'),
              const SizedBox(height: 16),
              if (items.isEmpty)
                _buildEmpty()
              else
                ...items.map((q) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _QuizCard(quiz: q),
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
            Icon(Icons.quiz_outlined, size: 64, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('No quizzes found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _SearchSection extends StatelessWidget {
  const _SearchSection();

  @override
  Widget build(BuildContext context) {
    return DharmaSearchBar(
      hintText: 'Search quizzes...',
      onChanged: (v) => Get.find<QuizListController>().onSearchChanged(v),
    );
  }
}

class _QuizCard extends StatelessWidget {
  final Quiz quiz;
  const _QuizCard({required this.quiz});

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/learning/quizzes/${quiz.id}/attempt', arguments: quiz),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.quiz_outlined, color: AppColors.governmentBlue, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quiz.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary, fontFamily: 'Outfit')),
                    if (quiz.description != null && quiz.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(quiz.description!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: _badge(quiz.quizType.replaceAll('_', ' ').toUpperCase())),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _difficultyChip(quiz.difficultyLabel, quiz.difficulty),
              if (quiz.questionCount != null)
                _infoChip('${quiz.questionCount} questions'),
              if (quiz.timeLimitSec != null)
                _infoChip('${quiz.timeLimitSec! ~/ 60} min'),
            ],
          ),
          if (quiz.bestScore != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.star, size: 16, color: Color(0xFFD4AF37)),
                const SizedBox(width: 4),
                Text('Best: ${quiz.bestScore}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF735C00))),
                if (quiz.attemptsCount != null) ...[
                  const SizedBox(width: 12),
                  Text('Attempts: ${quiz.attemptsCount}', style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFFFE088).withOpacity(0.3), borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: const TextStyle(color: Color(0xFF735C00), fontSize: 11, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
    );
  }

  Widget _difficultyChip(String label, int? difficulty) {
    final color = switch (difficulty) { 1 => const Color(0xFF198754), 2 => const Color(0xFFD4AF37), 3 => Colors.deepOrange, 4 => Colors.red, _ => const Color(0xFF198754) };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: const TextStyle(color: AppColors.governmentBlue, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}
