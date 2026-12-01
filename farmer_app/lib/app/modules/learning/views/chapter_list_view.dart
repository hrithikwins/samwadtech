import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../controllers/chapter_list_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class ChapterListView extends GetView<ChapterListController> {
  const ChapterListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(controller.scripture.value?.title ?? 'Chapters', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit'))),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.chapters.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: DharmaSearchBar(
                hintText: 'Search chapters...',
                onChanged: (v) => controller.searchQuery.value = v,
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.fetch,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  children: controller.filteredChapters.isEmpty
                      ? [_buildEmpty()]
                      : controller.filteredChapters.map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ChapterCard(chapter: c, scriptureTitle: controller.scripture.value?.title ?? '', scriptureId: controller.scriptureId),
                        )).toList(),
                ),
              ),
            ),
          ],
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
            Icon(Icons.menu_book, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 12),
            const Text('No chapters found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  final ScriptureChapter chapter;
  final String scriptureTitle;
  final String scriptureId;
  const _ChapterCard({required this.chapter, required this.scriptureTitle, required this.scriptureId});

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/learning/chapters/${chapter.id}/verses', arguments: chapter),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text('${chapter.number}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.governmentBlue))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(chapter.title ?? 'Chapter ${chapter.number}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.textPrimary)),
                if (chapter.titleSanskrit != null && chapter.titleSanskrit!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(chapter.titleSanskrit!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                  ),
              ],
            ),
          ),
          if (chapter.verseCount != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
              child: Text('${chapter.verseCount} verses', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.governmentBlue)),
            ),
        ],
      ),
    );
  }
}
