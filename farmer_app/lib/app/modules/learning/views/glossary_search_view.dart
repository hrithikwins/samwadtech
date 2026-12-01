import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../controllers/glossary_search_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class GlossarySearchView extends GetView<GlossarySearchController> {
  const GlossarySearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Sanskrit Glossary', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: DharmaSearchBar(
              hintText: 'Search Sanskrit terms...',
              onChanged: controller.onQueryChanged,
            ),
          ),
          Expanded(child: Obx(() {
            if (controller.query.isEmpty) return _buildRecentSearches();
            if (controller.query.value.length < 2) return const SizedBox.shrink();
            if (controller.isLoading.value) return const SizedBox.shrink();
            if (controller.results.isEmpty) return _buildNoResults();
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: controller.results.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _GlossaryEntryCard(entry: e),
              )).toList(),
            );
          })),
        ],
      ),
    );
  }

  Widget _buildRecentSearches() {
    if (controller.recentSearches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              Icon(Icons.translate, size: 56, color: AppColors.governmentBlue.withOpacity(0.15)),
              const SizedBox(height: 12),
              const Text('Search for Sanskrit words\nto see their meanings', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textTertiary, fontSize: 15)),
            ],
          ),
        ),
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text('Recent searches', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textSecondary)),
        ),
        ...controller.recentSearches.map((term) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: DharmaCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            onTap: () => controller.query.value = term,
            child: Row(
              children: [
                const Icon(Icons.history, size: 18, color: AppColors.textTertiary),
                const SizedBox(width: 10),
                Text(term, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            Icon(Icons.search_off, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 12),
            const Text('No terms found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _GlossaryEntryCard extends StatelessWidget {
  final GlossaryWord entry;
  const _GlossaryEntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/learning/glossary/${entry.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: const Color(0xFFD4AF37).withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.translate, color: Color(0xFF735C00), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.wordSanskrit, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary)),
                    Text(entry.wordIast, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                    if (entry.meaningPrimary != null && entry.meaningPrimary!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(entry.meaningPrimary!, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
            ],
          ),
          if (entry.partOfSpeech != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.06), borderRadius: BorderRadius.circular(8)),
              child: Text(entry.partOfSpeech!, style: const TextStyle(fontSize: 11, color: AppColors.governmentBlue)),
            ),
          ],
        ],
      ),
    );
  }
}
