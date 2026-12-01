import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/quiz_results_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class QuizResultsView extends GetView<QuizResultsController> {
  const QuizResultsView({super.key});

  @override
  Widget build(BuildContext context) {
    final a = controller.attempt.value;
    if (a == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Results', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: AppColors.governmentBlue,
          surfaceTintColor: Colors.white,
        ),
        body: const Center(child: Text('No results available', style: TextStyle(fontSize: 16, color: AppColors.textTertiary))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Quiz Results', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        child: Column(
          children: [
            const SizedBox(height: 24),
            _buildScoreCircle(a.percentage),
            const SizedBox(height: 8),
            Text(controller.message, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontFamily: 'Outfit')),
            const SizedBox(height: 8),
            _passBadge(controller.passed),
            const SizedBox(height: 24),
            _buildStatsCard(a),
            const SizedBox(height: 24),
            if (a.answers != null && a.answers!.isNotEmpty) _buildAnswerReview(a.answers!),
            const SizedBox(height: 24),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCircle(double percentage) {
    return SizedBox(
      width: 160, height: 160,
      child: CustomPaint(
        painter: _CircleProgressPainter(percentage: percentage / 100),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${percentage.toInt()}%', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 36, color: AppColors.textPrimary)),
              const Text('Score', style: TextStyle(fontSize: 12, color: AppColors.textTertiary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _passBadge(bool passed) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: passed ? const Color(0xFF198754).withOpacity(0.08) : Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        passed ? 'PASSED' : 'FAILED',
        style: TextStyle(color: passed ? const Color(0xFF198754) : Colors.red, fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildStatsCard(QuizAttempt a) {
    final minutes = a.timeTakenSec ~/ 60;
    final seconds = a.timeTakenSec % 60;
    return DharmaCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('${a.score}', 'Correct', const Color(0xFF198754)),
          _statItem('${a.totalPossible}', 'Total', AppColors.textPrimary),
          _statItem('${a.totalPossible - a.score}', 'Wrong', Colors.red.shade400),
          _statItem('${minutes}m ${seconds}s', 'Time', AppColors.governmentBlue),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22, color: color)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.textTertiary)),
      ],
    );
  }

  Widget _buildAnswerReview(List<AnswerRecord> answers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Answer Review', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary, fontFamily: 'Outfit')),
        const SizedBox(height: 12),
        ...answers.map((a) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DharmaCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(a.correct ? Icons.check_circle : Icons.cancel, color: a.correct ? const Color(0xFF198754) : Colors.red, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    a.submitted.isNotEmpty ? a.submitted : 'No answer',
                    style: TextStyle(fontSize: 14, color: a.correct ? const Color(0xFF198754) : Colors.red),
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              final quizId = controller.attempt.value?.quizId ?? '';
              Get.offNamed('/learning/quizzes/$quizId/attempt');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.governmentBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Try Again', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Get.offNamed('/learning/quizzes'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.governmentBlue,
              side: const BorderSide(color: Color(0xFFDDDDDD)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Back to Quizzes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          ),
        ),
      ],
    );
  }
}

class _CircleProgressPainter extends CustomPainter {
  final double percentage;
  _CircleProgressPainter({required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    final bgPaint = Paint()..color = const Color(0xFFEEEEEE)..style = PaintingStyle.stroke..strokeWidth = 10;
    canvas.drawCircle(center, radius, bgPaint);
    final progressPaint = Paint()
      ..color = percentage >= 0.6 ? const Color(0xFF198754) : AppColors.governmentBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2, 2 * pi * percentage, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _CircleProgressPainter old) => old.percentage != percentage;
}
