import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../core/widgets/co_presence_indicator.dart';
import '../controllers/stotram_browse_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class StotramBrowseView extends GetView<StotramBrowseController> {
  const StotramBrowseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Stotrams', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        final items = controller.stotrams;
        if (items.isEmpty && controller.isLoading.value) return _buildSkeleton();
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const _SearchField(),
              const SizedBox(height: 16),
              _FilterChips(deities: controller.deities, selected: controller.selectedDeity.value, onSelected: controller.filterBy),
              const SizedBox(height: 16),
              if (controller.isLoading.value && items.isNotEmpty) ...[
                const ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.governmentBlue),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              const CoPresenceIndicator(pageKey: 'stotrams_list', itemLabel: 'section'),
              const SizedBox(height: 16),
              if (items.isEmpty)
                _buildEmpty()
              else
                ...items.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _StotramCard(stotram: s),
                )),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        const _SearchField(),
        const SizedBox(height: 16),
        _FilterChips(deities: controller.deities, selected: controller.selectedDeity.value, onSelected: (_) {}),
        const SizedBox(height: 16),
        const ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(2)),
          child: LinearProgressIndicator(
            minHeight: 2,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.governmentBlue),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(4, (index) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            height: 84,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withOpacity(0.06)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 140,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            Icon(Icons.music_note_outlined, size: 64, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('No stotrams found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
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
      hintText: 'Search stotrams...',
      onChanged: (v) => Get.find<StotramBrowseController>().onSearchChanged(v),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final List<String> deities;
  final String? selected;
  final void Function(String?) onSelected;
  const _FilterChips({required this.deities, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: deities.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final isAll = i == 0;
          final d = isAll ? null : deities[i - 1];
          final isSel = selected == d;
          final label = isAll ? 'All' : d!;
          return ActionChip(
            label: Text(label, style: TextStyle(fontSize: 13, color: isSel ? Colors.white : AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
            backgroundColor: isSel ? AppColors.governmentBlue : AppColors.governmentBlue.withOpacity(0.06),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onPressed: () => onSelected(d),
          );
        },
      ),
    );
  }
}

class _StotramCard extends StatelessWidget {
  final Stotram stotram;
  const _StotramCard({required this.stotram});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.governmentBlue.withOpacity(0.06)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => Get.toNamed('/learning/stotrams/${stotram.id}'),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Elegant visual icon holder with soft orange/gold gradient
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF2CC), Color(0xFFFFD966)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD966).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: const Icon(Icons.music_note_rounded, color: Color(0xFF7F6000), size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stotram.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.textPrimary,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      if (stotram.titleSanskrit != null && stotram.titleSanskrit!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            stotram.titleSanskrit!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textTertiary,
                              fontFamily: 'NotoSansDevanagari',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (stotram.deity != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.governmentBlue.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                stotram.deity!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.governmentBlue,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ),
                          if (stotram.totalVerses > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD1E7DD),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${stotram.totalVerses} verses',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F5132),
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
