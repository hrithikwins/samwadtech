import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../controllers/verse_reader_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class VerseReaderView extends GetView<VerseReaderController> {
  const VerseReaderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text('${controller.chapter.displayTitle}  •  ${controller.progressText}', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit', fontSize: 16))),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.verses.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            Expanded(child: _buildVerseList()),
            _buildToggleBar(),
          ],
        );
      }),
    );
  }

  Widget _buildVerseList() {
    if (controller.verses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              Icon(Icons.menu_book, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
              const SizedBox(height: 12),
              const Text('No verses found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      itemCount: controller.verses.length,
      itemBuilder: (_, i) {
        final v = controller.verses[i];
        final isCurrent = i == controller.currentIndex.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DharmaCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: isCurrent ? AppColors.governmentBlue : AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                      child: Text('Verse ${v.verseNumber}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isCurrent ? Colors.white : AppColors.governmentBlue)),
                    ),
                    if (v.audioUrl != null)
                      const Icon(Icons.volume_up, size: 18, color: AppColors.textTertiary),
                  ],
                ),
                const SizedBox(height: 16),
                if (v.textSanskrit != null) ...[
                  Text(v.textSanskrit!, style: GoogleFonts.notoSans(fontSize: 22, fontWeight: FontWeight.w400, height: 1.6, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                ],
                if (v.textIast != null) ...[
                  Text(v.textIast!, style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic, height: 1.5, color: AppColors.textTertiary)),
                  const SizedBox(height: 12),
                ],
                Obx(() {
                  if (!controller.showWordByWord.value || v.wordByWord == null || v.wordByWord!.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return _buildWordBreakdown(v.wordByWord!);
                }),
                Obx(() {
                  if (!controller.showTranslation.value) return const SizedBox.shrink();
                  final availableLangs = controller.getAvailableLanguages(v);
                  if (availableLangs.isEmpty) return const SizedBox.shrink();

                  String activeLang = controller.selectedLanguage.value;
                  if (!availableLangs.contains(activeLang)) {
                    activeLang = availableLangs.first;
                  }

                  final translationText = controller.getTranslation(v, activeLang);
                  if (translationText == null) return const SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      if (availableLangs.length > 1)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: availableLangs.map((lang) {
                              final isSel = activeLang == lang;
                              return Padding(
                                padding: const EdgeInsets.only(right: 6, bottom: 8),
                                child: ChoiceChip(
                                  label: Text(lang, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSel ? Colors.white : AppColors.governmentBlue)),
                                  selected: isSel,
                                  selectedColor: AppColors.governmentBlue,
                                  backgroundColor: AppColors.governmentBlue.withOpacity(0.08),
                                  onSelected: (selected) {
                                    if (selected) controller.selectedLanguage.value = lang;
                                  },
                                  visualDensity: VisualDensity.compact,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.04), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.governmentBlue.withOpacity(0.08))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$activeLang Translation'.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.governmentBlue, letterSpacing: 1)),
                            const SizedBox(height: 6),
                            Text(translationText, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textPrimary)),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
                if (v.notes != null && v.notes!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(v.notes!, style: const TextStyle(fontSize: 12, color: AppColors.textTertiary, fontStyle: FontStyle.italic)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWordBreakdown(List<WordBreakdown> words) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.04), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.governmentBlue.withOpacity(0.08))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Text('WORD BY WORD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.governmentBlue, letterSpacing: 1.5)),
          ),
          ...words.map((w) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 80, child: Text(w.word, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary))),
                SizedBox(width: 100, child: Text(w.iast, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: AppColors.textTertiary))),
                Expanded(child: Text(w.meaningHindi, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary))),
              ],
            ),
          )),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildToggleBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Obx(() => _toggleButton('Show Translation', controller.showTranslation.value, AppColors.governmentBlue, () => controller.showTranslation.toggle())),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(() => _toggleButton('Show Word-by-Word', controller.showWordByWord.value, AppColors.governmentBlue, () => controller.showWordByWord.toggle())),
          ),
        ],
      ),
    );
  }

  Widget _toggleButton(String label, bool active, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? color.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? color : const Color(0xFFDDDDDD)),
        ),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? color : AppColors.textTertiary)),
      ),
    );
  }
}
