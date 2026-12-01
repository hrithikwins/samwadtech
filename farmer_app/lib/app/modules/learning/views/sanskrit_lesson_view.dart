import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/sanskrit_lesson_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class SanskritLessonView extends GetView<SanskritLessonController> {
  const SanskritLessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(controller.course.value?.title ?? 'Course', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit'))),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.course.value == null) return const SizedBox.shrink();
        final c = controller.course.value;
        if (c == null) {
          return Center(child: Padding(
            padding: const EdgeInsets.only(top: 80),
            child: Column(
              children: [
                Icon(Icons.info_outline, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
                const SizedBox(height: 12),
                const Text('Course not found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
              ],
            ),
          ));
        }
        return RefreshIndicator(
          onRefresh: controller.fetch,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            children: [
              _buildCourseInfoCard(c),
              const SizedBox(height: 24),
              const Text('Lessons', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary, fontFamily: 'Outfit')),
              const SizedBox(height: 12),
              ...controller.lessons.asMap().entries.map((e) => _buildLessonItem(e.value, e.key)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCourseInfoCard(SanskritCourse c) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(c.description ?? 'No description available', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary))),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFD4AF37).withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                child: Text(c.difficultyLabel, style: const TextStyle(color: Color(0xFF735C00), fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.auto_stories, size: 16, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text('${c.lessonCount} lessons', style: TextStyle(fontSize: 12, color: AppColors.textTertiary)),
              const SizedBox(width: 16),
              const Icon(Icons.stars, size: 16, color: Color(0xFFD4AF37)),
              const SizedBox(width: 4),
              Text('${(c.progress * 100).toInt()}% complete', style: TextStyle(fontSize: 12, color: AppColors.textTertiary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLessonItem(SanskritLesson lesson, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DharmaCard(
        padding: const EdgeInsets.all(12),
        onTap: () => Get.toNamed('/learning/sanskrit/lesson/${lesson.id}', arguments: lesson),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.governmentBlue.withOpacity(0.08)),
              child: Center(child: Text('${lesson.order}', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.title ?? 'Lesson ${lesson.order}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(_typeIcon(lesson.lessonType), size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(_typeLabel(lesson.lessonType), style: TextStyle(fontSize: 11, color: AppColors.textTertiary)),
                      if (lesson.exerciseCount > 0) ...[
                        const SizedBox(width: 12),
                        Text('${lesson.exerciseCount} exercises', style: TextStyle(fontSize: 11, color: AppColors.textTertiary)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (lesson.xpReward > 0)
              Column(
                children: [
                  const Icon(Icons.stars, size: 16, color: Color(0xFFD4AF37)),
                  Text('${lesson.xpReward}', style: TextStyle(fontSize: 10, color: Color(0xFFD4AF37))),
                ],
              ),
          ],
        ),
      ),
    );
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'theory': return Icons.menu_book;
      case 'practice': return Icons.edit_note;
      case 'quiz': return Icons.quiz_outlined;
      default: return Icons.circle;
    }
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'theory': return 'Theory';
      case 'practice': return 'Practice';
      case 'quiz': return 'Quiz';
      default: return type;
    }
  }
}
