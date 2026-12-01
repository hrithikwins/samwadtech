import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../core/widgets/co_presence_indicator.dart';
import '../controllers/scripture_browser_controller.dart';

class ScriptureBrowserView extends GetView<ScriptureBrowserController> {
  const ScriptureBrowserView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Scriptures', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        final items = controller.scriptures;
        if (items.isEmpty && controller.isLoading.value) return const SizedBox.shrink();
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const _SearchField(),
              const SizedBox(height: 16),
              _CategoryChips(categories: controller.categories, selected: controller.selectedCategory.value, onSelected: controller.filterBy),
              const SizedBox(height: 16),
              const CoPresenceIndicator(pageKey: 'scriptures_list', itemLabel: 'section'),
              const SizedBox(height: 16),
              if (items.isEmpty)
                _buildEmpty()
              else
                ...items.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ScriptureCard(scripture: s),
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
            Icon(Icons.menu_book_outlined, size: 64, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('No scriptures found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
            const SizedBox(height: 8),
            const Text('Try a different category', style: TextStyle(fontSize: 14, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return DharmaSearchBar(
      hintText: 'Search scriptures...',
      onChanged: (v) => Get.find<ScriptureBrowserController>().onSearchChanged(v),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final void Function(String?) onSelected;
  const _CategoryChips({required this.categories, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final isAll = i == 0;
          final cat = isAll ? null : categories[i - 1];
          final isSel = selected == cat;
          final label = isAll ? 'All' : cat!;
          return ActionChip(
            label: Text(label, style: TextStyle(fontSize: 13, color: isSel ? Colors.white : AppColors.governmentBlue, fontWeight: FontWeight.w500)),
            backgroundColor: isSel ? AppColors.governmentBlue : AppColors.governmentBlue.withOpacity(0.08),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onPressed: () => onSelected(cat),
          );
        },
      ),
    );
  }
}

class _ScriptureCard extends StatelessWidget {
  final dynamic scripture;
  const _ScriptureCard({required this.scripture});

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/learning/scripture?id=${scripture.id}'),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
            child: Icon(scripture.categoryIcon, size: 22, color: AppColors.governmentBlue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(scripture.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.textPrimary)),
                if (scripture.titleSanskrit != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(scripture.titleSanskrit!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary, fontStyle: FontStyle.italic)),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _chip(scripture.categoryLabel, AppColors.governmentBlue),
                    if (scripture.totalChapters != null) _chip('${scripture.totalChapters} chapters', const Color(0xFF6B7280)),
                    if (scripture.totalVerses != null) _chip('${scripture.totalVerses} verses', const Color(0xFF198754)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
    );
  }
}
