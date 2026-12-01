import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_button.dart';
import '../controllers/course_detail_controller.dart';

class CourseDetailView extends GetView<CourseDetailController> {
  const CourseDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(controller.courseDetail.value?.course.title ?? 'Course Details', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit'))),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.courseDetail.value == null) return const SizedBox.shrink();
        final detail = controller.courseDetail.value;
        if (detail == null) {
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
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DharmaCard(
                padding: const EdgeInsets.all(16),
                child: Text(detail.course.description, style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.5)),
              ),
              const SizedBox(height: 28),
              _buildSectionHeader('Teacher & Lineage'),
              const SizedBox(height: 8),
              DharmaCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.person, color: AppColors.governmentBlue, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(detail.teacherName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary)),
                          if (detail.teacher.bio != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(detail.teacher.bio!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _buildSectionHeader('Curriculum'),
              const SizedBox(height: 8),
              ...detail.modules.map((m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DharmaCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.textPrimary)),
                      if (m.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(m.description, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        ),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: 28),
              _buildSectionHeader('Study Circle'),
              const SizedBox(height: 8),
              DharmaCard(
                padding: const EdgeInsets.all(16),
                onTap: () {},
                child: Row(
                  children: [
                    const Icon(Icons.groups, color: AppColors.governmentBlue, size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Join the Study Circle', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.textPrimary)),
                          const Text('Learn together with peers and gurus', style: TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.add_circle_outline, color: AppColors.governmentBlue),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: DharmaButton(
                  label: 'Enroll in Program',
                  onPressed: controller.enroll,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary, fontFamily: 'Outfit'));
  }
}
