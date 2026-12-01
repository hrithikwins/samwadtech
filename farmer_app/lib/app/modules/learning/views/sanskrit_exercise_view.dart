import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/sanskrit_exercise_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class SanskritExerciseView extends GetView<SanskritExerciseController> {
  const SanskritExerciseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(controller.lesson.title ?? 'Exercise', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Obx(() {
            if (controller.exercises.isEmpty) return const SizedBox();
            return ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: controller.progress,
                backgroundColor: const Color(0xFFEEEEEE),
                valueColor: const AlwaysStoppedAnimation(AppColors.governmentBlue),
                minHeight: 4,
              ),
            );
          }),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.exercises.isEmpty) return const SizedBox.shrink();
        if (controller.exercises.isEmpty) {
          return Center(child: Padding(
            padding: const EdgeInsets.only(top: 80),
            child: Column(
              children: [
                Icon(Icons.info_outline, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
                const SizedBox(height: 12),
                const Text('No exercises available', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
              ],
            ),
          ));
        }
        final exercise = controller.currentExercise;
        if (exercise == null) return _buildComplete();
        return Column(
          children: [
            _buildScoreBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildExerciseCard(exercise),
                    if (controller.hasAnswered.value) ...[
                      const SizedBox(height: 16),
                      _buildFeedback(exercise),
                    ],
                  ],
                ),
              ),
            ),
            _buildBottomButton(exercise),
          ],
        );
      }),
    );
  }

  Widget _buildScoreBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.stars, size: 18, color: Color(0xFFD4AF37)),
          const SizedBox(width: 4),
          Obx(() => Text('${controller.score.value}/${controller.exercises.length}', style: const TextStyle(color: Color(0xFF735C00), fontWeight: FontWeight.w600, fontSize: 14))),
          const Spacer(),
          Obx(() => Text('${controller.currentIndex.value + 1}/${controller.exercises.length}', style: const TextStyle(fontSize: 12, color: AppColors.textTertiary))),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(SanskritExercise exercise) {
    return DharmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
            child: Text(_typeLabel(exercise.exerciseType), style: TextStyle(color: AppColors.governmentBlue, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 20),
          if (exercise.promptSanskrit != null) ...[
            Text(exercise.promptSanskrit!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, height: 1.6, letterSpacing: 1, color: AppColors.textPrimary, fontFamily: 'NotoSansDevanagari')),
            const SizedBox(height: 12),
          ],
          if (exercise.prompt != null) ...[
            Text(exercise.prompt!, style: const TextStyle(fontSize: 18, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
          ],
          if (exercise.isMultipleChoice && exercise.options != null) _buildOptions(exercise),
          if (exercise.isFillBlank) _buildFillBlank(exercise),
        ],
      ),
    );
  }

  Widget _buildOptions(SanskritExercise exercise) {
    final options = exercise.options!;
    return Column(
      children: List.generate(options.length, (i) {
        final option = options[i];
        final isSelected = controller.selectedAnswer.value == option;
        final isCorrectAnswer = option == exercise.correctAnswer;
        Color? bgColor;
        if (controller.hasAnswered.value) {
          if (isCorrectAnswer) bgColor = const Color(0xFF198754).withOpacity(0.08);
          else if (isSelected && !isCorrectAnswer) bgColor = Colors.red.withOpacity(0.08);
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SizedBox(
            width: double.infinity,
            child: Obx(() => ElevatedButton(
              onPressed: controller.hasAnswered.value ? null : () => controller.submitAnswer(option),
              style: ElevatedButton.styleFrom(
                backgroundColor: bgColor ?? Colors.white,
                foregroundColor: AppColors.textPrimary,
                disabledBackgroundColor: bgColor ?? Colors.white,
                disabledForegroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? (controller.isCorrect.value ? const Color(0xFF198754) : Colors.red)
                        : const Color(0xFFEEEEEE),
                  ),
                ),
              ),
              child: Text(option, style: const TextStyle(fontSize: 16)),
            )),
          ),
        );
      }),
    );
  }

  Widget _buildFillBlank(SanskritExercise exercise) {
    final textController = TextEditingController();
    return Column(
      children: [
        Obx(() {
          if (controller.hasAnswered.value) {
            final submitted = controller.selectedAnswer.value ?? '';
            final isCorrect = submitted == exercise.correctAnswer;
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCorrect ? const Color(0xFF198754).withOpacity(0.08) : Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isCorrect ? const Color(0xFF198754) : Colors.red),
              ),
              child: Text(submitted, style: const TextStyle(fontSize: 18, color: AppColors.textPrimary)),
            );
          }
          return TextField(
            controller: textController,
            decoration: InputDecoration(
              hintText: 'Type your answer...',
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEEEEEE))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEEEEEE))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.governmentBlue)),
            ),
            style: const TextStyle(fontSize: 18, color: AppColors.textPrimary),
            onSubmitted: (v) {
              if (v.trim().isNotEmpty) controller.submitAnswer(v.trim());
            },
          );
        }),
        const SizedBox(height: 12),
        if (!controller.hasAnswered.value)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (textController.text.trim().isNotEmpty) {
                  controller.submitAnswer(textController.text.trim());
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }

  Widget _buildFeedback(SanskritExercise exercise) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(controller.isCorrect.value ? Icons.check_circle : Icons.cancel, color: controller.isCorrect.value ? const Color(0xFF198754) : Colors.red, size: 20),
              const SizedBox(width: 8),
              Text(controller.isCorrect.value ? 'Correct!' : 'Incorrect', style: TextStyle(fontWeight: FontWeight.w600, color: controller.isCorrect.value ? const Color(0xFF198754) : Colors.red)),
            ],
          ),
          if (!controller.isCorrect.value && exercise.correctAnswer != null) ...[
            const SizedBox(height: 8),
            Text('Correct answer: ${exercise.correctAnswer}', style: const TextStyle(fontSize: 14, color: Color(0xFF198754))),
          ],
          if (exercise.explanation != null && exercise.explanation!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(exercise.explanation!, style: TextStyle(fontSize: 13, color: AppColors.textTertiary)),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomButton(SanskritExercise exercise) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Obx(() {
            if (!controller.hasAnswered.value) return const SizedBox();
            return ElevatedButton(
              onPressed: controller.isLast ? controller.complete : controller.next,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(controller.isLast ? 'Complete Lesson' : 'Next', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  if (!controller.isLast) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                  ],
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildComplete() {
    final totalXp = controller.exercises.fold<int>(0, (sum, e) => sum + (e.xpReward ?? 10));
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.celebration, size: 64, color: const Color(0xFFD4AF37)),
            const SizedBox(height: 20),
            const Text('Lesson Complete!', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24, color: AppColors.textPrimary, fontFamily: 'Outfit')),
            const SizedBox(height: 12),
            Obx(() => Text('Score: ${controller.score.value}/${controller.exercises.length}', style: const TextStyle(fontSize: 18, color: AppColors.textSecondary))),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.stars, size: 24, color: Color(0xFFD4AF37)),
                const SizedBox(width: 6),
                Text('+$totalXp XP', style: const TextStyle(color: Color(0xFF735C00), fontWeight: FontWeight.w600, fontSize: 20)),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Back to Lessons', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(String type) {
    if (type.contains('translate')) return 'Translate';
    if (type.contains('multiple_choice')) return 'Multiple Choice';
    if (type.contains('fill_blank')) return 'Fill Blank';
    if (type.contains('match')) return 'Match';
    if (type.contains('rearrange')) return 'Reorder';
    return 'Exercise';
  }
}
