import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/school_browse_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class SchoolBrowseView extends GetView<SchoolBrowseController> {
  const SchoolBrowseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Philosophical Schools', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.schools.isEmpty) return const SizedBox.shrink();
        return RefreshIndicator(
          onRefresh: controller.fetch,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              _CategoryChips(
                categories: controller.categories,
                selected: controller.selectedCategory.value,
                onSelected: (c) => controller.selectedCategory.value = c,
              ),
              const SizedBox(height: 16),
              if (controller.schools.isEmpty)
                _buildEmpty()
              else
                ...controller.schools.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SchoolCard(school: s),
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
            Icon(Icons.school_outlined, size: 64, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('No schools found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String> onSelected;
  const _CategoryChips({required this.categories, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: ['All', ...categories].map((c) {
          final isSelected = selected == null ? c == 'All' : c == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              label: Text(c, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : AppColors.governmentBlue)),
              backgroundColor: isSelected ? AppColors.governmentBlue : AppColors.governmentBlue.withOpacity(0.08),
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              onPressed: () => onSelected(isSelected ? '' : c),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SchoolCard extends StatelessWidget {
  final PhilosophicalSchool school;
  const _SchoolCard({required this.school});

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/learning/schools/${school.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: const Color(0xFFD4AF37).withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.school, color: Color(0xFF735C00), size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(school.nameEnglish, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary, fontFamily: 'Outfit')),
                    if (school.founder != null)
                      Text(school.founder!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
                child: Text(school.categoryLabel, style: const TextStyle(color: AppColors.governmentBlue, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          if (school.description != null && school.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(school.description!, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ],
      ),
    );
  }
}
