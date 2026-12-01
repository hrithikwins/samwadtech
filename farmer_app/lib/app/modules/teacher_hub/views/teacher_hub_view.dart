import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/teacher_hub_controller.dart';

class TeacherHubView extends GetView<TeacherHubController> {
  const TeacherHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator());
        }

        final data = controller.organizationData;

        return CustomScrollView(
          slivers: [
            CinematicSliverAppBar(
              title: data?['name']?.toString() ?? 'Teacher',
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileHeader(data),
                    const SizedBox(height: 32),
                    _buildAbout(data),
                    const SizedBox(height: 32),
                    _buildCourses(),
                    const SizedBox(height: 32),
                    _buildPrograms(data),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildProfileHeader(dynamic data) {
    return Row(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: AppColors.warmWhite,
          child: Icon(CupertinoIcons.person_crop_circle, size: 48, color: AppColors.heritageBrown),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data?['name']?.toString() ?? 'Teacher',
                style: AppTheme.headlineStyle.copyWith(fontSize: 22),
              ),
              if (data?['tradition'] != null)
                Text(data!['tradition'].toString(), style: AppTheme.labelStyle.copyWith(fontSize: 13)),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(CupertinoIcons.star_fill, size: 14, color: AppColors.templeGold),
                  const SizedBox(width: 4),
                  Text('4.8', style: AppTheme.bodyStyle.copyWith(fontSize: 13)),
                  const SizedBox(width: 16),
                  const Icon(CupertinoIcons.person_3, size: 14, color: AppColors.heritageBrownLight),
                  const SizedBox(width: 4),
                  Text('120 students', style: AppTheme.bodyStyle.copyWith(fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAbout(dynamic data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ABOUT', style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12)),
        const SizedBox(height: 12),
        Text(
          data?['description']?.toString() ?? 'A dedicated teacher on the Dharma path.',
          style: AppTheme.bodyStyle.copyWith(height: 1.6),
        ),
      ],
    );
  }

  Widget _buildCourses() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('COURSES', style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12)),
        const SizedBox(height: 12),
        DharmaCard(
          onTap: () => Get.toNamed('/learning-hub'),
          child: Row(
            children: [
              const Icon(CupertinoIcons.book, color: AppColors.templeGold),
              const SizedBox(width: 16),
              Expanded(
                child: Text('View courses by this teacher', style: AppTheme.bodyStyle),
              ),
              const Icon(CupertinoIcons.chevron_right, size: 16, color: AppColors.heritageBrownLight),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrograms(dynamic data) {
    if (data?['learningPrograms'] == null || (data!['learningPrograms'] as List).isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PROGRAMS', style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 12)),
        const SizedBox(height: 12),
        ...data.learningPrograms.map((p) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.warmWhite),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${p['title'] ?? p['name'] ?? 'Program'}', style: AppTheme.bodyStyle),
          );
        }),
      ],
    );
  }
}
