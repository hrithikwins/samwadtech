import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/glossary_word_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class GlossaryWordView extends GetView<GlossaryWordController> {
  const GlossaryWordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(controller.word.value?.wordSanskrit ?? 'Glossary', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit'))),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.word.value == null) return const SizedBox.shrink();
        final w = controller.word.value;
        if (w == null) return _buildError();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(w),
              const SizedBox(height: 24),
              _buildMeanings(w),
              if (w.root != null || w.partOfSpeech != null) ...[
                const SizedBox(height: 24),
                _buildGrammarInfo(w),
              ],
              if (w.usageExamples != null && w.usageExamples!.isNotEmpty) ...[
                const SizedBox(height: 24),
                _buildUsageExamples(w.usageExamples!),
              ],
              if (w.tags != null && w.tags!.isNotEmpty) ...[
                const SizedBox(height: 24),
                _buildTags(w.tags!),
              ],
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
            const Text('Word not found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(GlossaryWord w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(w.wordSanskrit, style: GoogleFonts.notoSansDevanagari(fontSize: 36, fontWeight: FontWeight.w600, color: AppColors.governmentBlue)),
            ),
            if (w.audioUrl != null)
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                child: IconButton(icon: const Icon(Icons.volume_up, color: AppColors.governmentBlue), onPressed: () {}),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(w.wordIast, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 20, color: AppColors.textSecondary)),
        if (w.wordPhonetic != null) ...[
          const SizedBox(height: 4),
          Text('Pronounced: ${w.wordPhonetic}', style: TextStyle(fontSize: 12, color: AppColors.textTertiary)),
        ],
      ],
    );
  }

  Widget _buildMeanings(GlossaryWord w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (w.partOfSpeech != null)
              _badge(w.posLabel, const Color(0xFFD4AF37)),
            if (w.gender != null) ...[
              const SizedBox(width: 8),
              _badge(w.gender!, AppColors.textTertiary),
            ],
          ],
        ),
        const SizedBox(height: 16),
        if (w.meaningPrimary != null)
          Text(w.meaningPrimary!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        if (w.meaningHindi != null) ...[
          const SizedBox(height: 4),
          Text(w.meaningHindi!, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
        ],
        if (w.meaningSecondary != null && w.meaningSecondary!.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text('Secondary Meanings', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textTertiary)),
          const SizedBox(height: 6),
          ...w.meaningSecondary!.map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.circle, size: 6, color: AppColors.textTertiary),
                const SizedBox(width: 8),
                Expanded(child: Text(m, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary))),
              ],
            ),
          )),
        ],
      ],
    );
  }

  Widget _buildGrammarInfo(GlossaryWord w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Grammar', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary, fontFamily: 'Outfit')),
        const SizedBox(height: 8),
        if (w.root != null) _infoRow('Root', w.root!),
        if (w.partOfSpeech != null) _infoRow('Part of Speech', w.posLabel),
        if (w.gender != null) _infoRow('Gender', w.gender!),
      ],
    );
  }

  Widget _buildUsageExamples(List<UsageExample> examples) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Usage Examples', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary, fontFamily: 'Outfit')),
        const SizedBox(height: 8),
        ...examples.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DharmaCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.sanskrit, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(e.iast, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: AppColors.textTertiary)),
                const SizedBox(height: 4),
                Text(e.translation, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildTags(List<String> tags) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: tags.map((t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(16)),
        child: Text(t, style: const TextStyle(fontSize: 12, color: AppColors.governmentBlue, fontWeight: FontWeight.w500)),
      )).toList(),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textTertiary))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary))),
        ],
      ),
    );
  }
}
