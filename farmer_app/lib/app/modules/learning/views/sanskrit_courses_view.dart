import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/co_presence_indicator.dart';
import '../controllers/sanskrit_courses_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class SanskritCoursesView extends GetView<SanskritCoursesController> {
  const SanskritCoursesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Sanskrit', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        final courses = controller.courses;
        if (courses.isEmpty && controller.isLoading.value) return const SizedBox.shrink();
        return RefreshIndicator(
          onRefresh: controller.fetch,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const CoPresenceIndicator(pageKey: 'sanskrit_list', itemLabel: 'module'),
              const SizedBox(height: 16),
              if (courses.isEmpty)
                _buildEmpty()
              else
                ...courses.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _CourseCard(course: c),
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
            Icon(Icons.translate, size: 64, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('No courses available', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final SanskritCourse course;
  const _CourseCard({required this.course});

  @override
  Widget build(BuildContext context) {
    final started = course.progress > 0;
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/learning/sanskrit/course/${course.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.menu_book, color: AppColors.governmentBlue, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary, fontFamily: 'Outfit')),
                    if (course.description != null && course.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(course.description!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _difficultyBadge(course.difficultyLabel, course.difficulty),
            ],
          ),
          if (started) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: course.progress,
                backgroundColor: AppColors.governmentBlue.withOpacity(0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF198754)),
                minHeight: 6),
            ),
            const SizedBox(height: 4),
            Text('${(course.progress * 100).toInt()}% complete', style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
          ],
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(started ? 'Continue' : 'Start', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward, size: 18, color: AppColors.governmentBlue),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _difficultyBadge(String label, int? difficulty) {
    final color = switch (difficulty) { 1 => const Color(0xFF198754), 2 => const Color(0xFFD4AF37), 3 => Colors.deepOrange, 4 => Colors.red, _ => const Color(0xFF198754) };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
