import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/school_detail_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class SchoolDetailView extends GetView<SchoolDetailController> {
  const SchoolDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(controller.school.value?.nameEnglish ?? 'School', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit'))),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.school.value == null) return const SizedBox.shrink();
        final s = controller.school.value;
        if (s == null) return _buildError();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(s),
              const SizedBox(height: 24),
              if (s.description != null) _buildDescription(s.description!),
              if (s.keyTenets.isNotEmpty) ...[
                const SizedBox(height: 24),
                _buildTenets(s.keyTenets),
              ],
              const SizedBox(height: 24),
              _buildCoreTexts(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('School not found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(PhilosophicalSchool s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (s.nameSanskrit != null)
          Text(s.nameSanskrit!, style: GoogleFonts.notoSansDevanagari(fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.governmentBlue)),
        const SizedBox(height: 4),
        Text(s.nameEnglish, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        Row(
          children: [
            _badge(s.categoryLabel, AppColors.governmentBlue),
            if (s.founder != null) ...[
              const SizedBox(width: 12),
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: AppColors.textTertiary),
                  const SizedBox(width: 4),
                  Text(s.founder!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildDescription(String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Description', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary, fontFamily: 'Outfit')),
        const SizedBox(height: 8),
        DharmaCard(
          padding: const EdgeInsets.all(16),
          child: Text(description, style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.6)),
        ),
      ],
    );
  }

  Widget _buildTenets(List<SchoolTenet> tenets) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Key Tenets', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary, fontFamily: 'Outfit')),
        const SizedBox(height: 8),
        ...tenets.map((t) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: DharmaCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (t.sanskrit != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('"${t.sanskrit}"', style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 15, color: Color(0xFF735C00), fontWeight: FontWeight.w500)),
                  ),
                Text(t.english, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildCoreTexts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Core Texts', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary, fontFamily: 'Outfit')),
        const SizedBox(height: 8),
        DharmaCard(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text('Core texts coming soon', style: TextStyle(fontSize: 14, color: AppColors.textTertiary)),
          ),
        ),
      ],
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
