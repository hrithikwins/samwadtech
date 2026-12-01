import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/quiz_attempt_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class QuizAttemptView extends GetView<QuizAttemptController> {
  const QuizAttemptView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() {
          final q = controller.currentQuestion;
          return Text(q != null ? 'Q${controller.currentIndex.value + 1}' : controller.quiz.title, style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit'));
        }),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
        actions: [
          Obx(() {
            final remaining = controller.timeRemaining.value;
            if (controller.quiz.timeLimitSec == null) return const SizedBox();
            final min = remaining ~/ 60;
            final sec = remaining % 60;
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: Text('${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}', style: const TextStyle(color: Color(0xFF735C00), fontWeight: FontWeight.w600, fontSize: 16))),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.questions.isEmpty) return const SizedBox.shrink();
        if (controller.currentQuestion == null) {
          return Center(child: Padding(
            padding: const EdgeInsets.only(top: 80),
            child: Column(
              children: [
                Icon(Icons.info_outline, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
                const SizedBox(height: 12),
                const Text('No questions available', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
              ],
            ),
          ));
        }
        return Column(
          children: [
            _buildProgressBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                child: _buildQuestionCard(),
              ),
            ),
            _buildBottomBar(),
          ],
        );
      }),
    );
  }

  Widget _buildProgressBar() {
    return Obx(() {
      final total = controller.questions.length;
      final current = controller.currentIndex.value + 1;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: current / total,
            backgroundColor: const Color(0xFFEEEEEE),
            valueColor: const AlwaysStoppedAnimation(AppColors.governmentBlue),
            minHeight: 6,
          ),
        ),
      );
    });
  }

  Widget _buildQuestionCard() {
    return Obx(() {
      final q = controller.currentQuestion;
      if (q == null) return const SizedBox();
      return DharmaCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _badge(q.questionType),
            const SizedBox(height: 16),
            Text(q.prompt, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 20, color: AppColors.textPrimary)),
            if (q.promptSanskrit != null && q.promptSanskrit!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(q.promptSanskrit!, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 16, color: AppColors.textSecondary)),
            ],
            const SizedBox(height: 24),
            _buildQuestionBody(q),
            if (controller.hasAnswered.value && q.explanation != null) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.04), borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Explanation', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.governmentBlue, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Text(q.explanation!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildQuestionBody(QuizQuestion q) {
    if (q.isMultipleChoice) return _buildMcqOptions(q);
    if (q.isFillBlank) return _buildFillBlank(q);
    if (q.isShortAnswer) return _buildShortAnswer(q);
    if (q.isMatching) return _buildMatching(q);
    if (q.isReorder) return _buildReorder(q);
    if (q.isCompleteShloka) return _buildCompleteShloka(q);
    return _buildFallback(q);
  }

  Widget _buildMcqOptions(QuizQuestion q) {
    final options = q.options ?? [];
    return Column(
      children: List.generate(options.length, (i) {
        final option = options[i];
        return Obx(() {
          final isSelected = controller.selectedAnswer.value == option;
          final isCorrect = option == q.correctAnswer;
          Color? cardColor;
          Color textColor = AppColors.textPrimary;
          if (controller.hasAnswered.value) {
            if (isCorrect) {
              cardColor = const Color(0xFF198754).withOpacity(0.06);
              textColor = const Color(0xFF198754);
            } else if (isSelected && !isCorrect) {
              cardColor = Colors.red.withOpacity(0.06);
              textColor = Colors.red;
            }
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DharmaCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: cardColor,
              onTap: controller.hasAnswered.value ? null : () => controller.submitAnswer(option),
              child: Row(
                children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: controller.hasAnswered.value && isCorrect ? const Color(0xFF198754) : isSelected ? AppColors.governmentBlue : const Color(0xFFDDDDDD)),
                      color: controller.hasAnswered.value && isCorrect ? const Color(0xFF198754).withOpacity(0.06) : isSelected ? AppColors.governmentBlue.withOpacity(0.06) : Colors.transparent,
                    ),
                    child: Center(child: Text(String.fromCharCode(65 + i), style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 13))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(option, style: TextStyle(fontSize: 15, color: textColor, fontWeight: FontWeight.w500))),
                  if (controller.hasAnswered.value && isCorrect)
                    const Icon(Icons.check_circle, color: Color(0xFF198754), size: 22)
                  else if (controller.hasAnswered.value && isSelected && !isCorrect)
                    const Icon(Icons.cancel, color: Colors.red, size: 22),
                ],
              ),
            ),
          );
        });
      }),
    );
  }

  Widget _buildFillBlank(QuizQuestion q) {
    final textController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: textController,
          decoration: InputDecoration(
            hintText: 'Type your answer...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.governmentBlue)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.hasAnswered.value) {
            final correct = controller.selectedAnswer.value == q.correctAnswer;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: correct ? const Color(0xFF198754).withOpacity(0.08) : Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                correct ? 'Correct!' : 'Incorrect. Correct answer: ${q.correctAnswer}',
                style: TextStyle(color: correct ? const Color(0xFF198754) : Colors.red, fontWeight: FontWeight.w600),
              ),
            );
          }
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final answer = textController.text.trim();
                if (answer.isNotEmpty) controller.submitAnswer(answer);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildShortAnswer(QuizQuestion q) {
    final textController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: textController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Write your answer...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.governmentBlue)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.hasAnswered.value) {
            final correct = controller.selectedAnswer.value == q.correctAnswer;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: correct ? const Color(0xFF198754).withOpacity(0.08) : Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    correct ? 'Correct!' : 'Incorrect.',
                    style: TextStyle(color: correct ? const Color(0xFF198754) : Colors.red, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  if (!correct) ...[
                    const SizedBox(height: 4),
                    Text('Correct answer: ${q.correctAnswer}', style: const TextStyle(color: AppColors.textTertiary, fontSize: 13)),
                  ],
                ],
              ),
            );
          }
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final answer = textController.text.trim();
                if (answer.isNotEmpty) controller.submitAnswer(answer);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMatching(QuizQuestion q) {
    final options = q.options ?? [];
    return Column(
      children: List.generate(options.length, (i) {
        final option = options[i];
        return Obx(() {
          final isSelected = controller.selectedAnswer.value == option;
          final isCorrect = option == q.correctAnswer;
          Color? cardColor;
          Color textColor = AppColors.textPrimary;
          if (controller.hasAnswered.value) {
            if (isCorrect) {
              cardColor = const Color(0xFF198754).withOpacity(0.06);
              textColor = const Color(0xFF198754);
            } else if (isSelected && !isCorrect) {
              cardColor = Colors.red.withOpacity(0.06);
              textColor = Colors.red;
            }
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DharmaCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: cardColor,
              onTap: controller.hasAnswered.value ? null : () => controller.submitAnswer(option),
              child: Row(
                children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: controller.hasAnswered.value && isCorrect ? const Color(0xFF198754) : isSelected ? AppColors.governmentBlue : const Color(0xFFDDDDDD)),
                      color: controller.hasAnswered.value && isCorrect ? const Color(0xFF198754).withOpacity(0.06) : isSelected ? AppColors.governmentBlue.withOpacity(0.06) : Colors.transparent,
                    ),
                    child: Center(child: Text(String.fromCharCode(65 + i), style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 13))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(option, style: TextStyle(fontSize: 14, color: textColor))),
                  if (controller.hasAnswered.value && isCorrect)
                    const Icon(Icons.check_circle, color: Color(0xFF198754), size: 20)
                  else if (controller.hasAnswered.value && isSelected && !isCorrect)
                    const Icon(Icons.cancel, color: Colors.red, size: 20),
                ],
              ),
            ),
          );
        });
      }),
    );
  }

  Widget _buildReorder(QuizQuestion q) {
    final options = q.options ?? [];
    return Obx(() {
      final selected = controller.selectedAnswer.value ?? '';
      return Column(
        children: [
          ...List.generate(options.length, (i) {
            final item = options[i];
            final idx = selected.split(',').indexOf('$i');
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DharmaCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                onTap: controller.hasAnswered.value ? null : () {
                  final parts = selected.split(',').where((s) => s.isNotEmpty).toList();
                  if (parts.contains('$i')) {
                    parts.remove('$i');
                  } else {
                    parts.add('$i');
                  }
                  controller.selectedAnswer.value = parts.join(',');
                },
                child: Row(
                  children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: idx >= 0 ? AppColors.governmentBlue.withOpacity(0.1) : Colors.transparent,
                        border: Border.all(color: idx >= 0 ? AppColors.governmentBlue : const Color(0xFFDDDDDD)),
                      ),
                      child: Center(
                        child: idx >= 0
                            ? Text('${idx + 1}', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontSize: 13))
                            : const Icon(Icons.drag_handle, size: 18, color: Color(0xFFCCCCCC)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary))),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.hasAnswered.value ? null : () {
                final parts = selected.split(',').where((s) => s.isNotEmpty).toList();
                if (parts.length == options.length) {
                  final answer = parts.map((p) => options[int.parse(p)]).join('|');
                  controller.submitAnswer(answer);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Confirm Order', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildCompleteShloka(QuizQuestion q) {
    final options = q.options ?? [];
    return Column(
      children: List.generate(options.length, (i) {
        final option = options[i];
        return Obx(() {
          final isSelected = controller.selectedAnswer.value == option;
          final isCorrect = option == q.correctAnswer;
          Color? cardColor;
          Color textColor = AppColors.textPrimary;
          if (controller.hasAnswered.value) {
            if (isCorrect) {
              cardColor = const Color(0xFF198754).withOpacity(0.06);
              textColor = const Color(0xFF198754);
            } else if (isSelected && !isCorrect) {
              cardColor = Colors.red.withOpacity(0.06);
              textColor = Colors.red;
            }
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DharmaCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: cardColor,
              onTap: controller.hasAnswered.value ? null : () => controller.submitAnswer(option),
              child: Row(
                children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: isCorrect && controller.hasAnswered.value ? const Color(0xFF198754) : isSelected ? AppColors.governmentBlue : const Color(0xFFDDDDDD)),
                      color: isCorrect && controller.hasAnswered.value ? const Color(0xFF198754).withOpacity(0.06) : isSelected ? AppColors.governmentBlue.withOpacity(0.06) : Colors.transparent,
                    ),
                    child: Center(child: Text(String.fromCharCode(65 + i), style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 13))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(option, style: TextStyle(fontSize: 15, color: textColor))),
                  if (controller.hasAnswered.value && isCorrect)
                    const Icon(Icons.check_circle, color: Color(0xFF198754), size: 22)
                  else if (controller.hasAnswered.value && isSelected && !isCorrect)
                    const Icon(Icons.cancel, color: Colors.red, size: 22),
                ],
              ),
            ),
          );
        });
      }),
    );
  }

  Widget _buildFallback(QuizQuestion q) {
    final textController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Type your answer below:', style: TextStyle(color: AppColors.textTertiary, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: textController,
          maxLines: 2,
          decoration: InputDecoration(
            hintText: 'Your answer...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.governmentBlue)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.hasAnswered.value) {
            final correct = controller.selectedAnswer.value == q.correctAnswer;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: correct ? const Color(0xFF198754).withOpacity(0.08) : Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                correct ? 'Correct!' : 'Incorrect. Answer: ${q.correctAnswer}',
                style: TextStyle(color: correct ? const Color(0xFF198754) : Colors.red, fontWeight: FontWeight.w600),
              ),
            );
          }
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final answer = textController.text.trim();
                if (answer.isNotEmpty) controller.submitAnswer(answer);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Obx(() {
      if (!controller.hasAnswered.value) return const SizedBox();
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFEEEEEE)))),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.isLast ? controller.finish : controller.next,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.governmentBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(controller.isLast ? 'Finish Quiz' : 'Next Question', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          ),
        ),
      );
    });
  }

  Widget _badge(String questionType) {
    final labels = {
      'multiple_choice': 'Multiple Choice',
      'true_false': 'True / False',
      'fill_blank': 'Fill in the Blank',
      'sandhi_split': 'Sandhi Split',
      'case_identification': 'Case Identification',
      'short_answer': 'Short Answer',
      'matching': 'Matching',
      'match_pairs': 'Match Pairs',
      'reorder_shloka': 'Reorder Shloka',
      'reorder': 'Reorder',
      'complete_shloka_second_half': 'Complete the Shloka',
      'complete_shloka': 'Complete the Shloka',
    };
    final label = labels[questionType] ?? questionType.replaceAll('_', ' ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
      child: Text(label.toUpperCase(), style: const TextStyle(color: AppColors.governmentBlue, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
