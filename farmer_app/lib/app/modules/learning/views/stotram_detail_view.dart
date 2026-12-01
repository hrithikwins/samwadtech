import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/co_presence_indicator.dart';
import '../controllers/stotram_detail_controller.dart';

class StotramDetailView extends GetView<StotramDetailController> {
  const StotramDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(controller.stotram.value?.title ?? 'Stotram', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit'))),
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
            _buildBottomControls(),
          ],
        );
      }),
    );
  }

  Widget _buildVerseList() {
    if (controller.verses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Column(
            children: [
              Icon(Icons.auto_stories, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
              const SizedBox(height: 12),
              const Text('No verses found', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: controller.verses.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: CoPresenceIndicator(pageKey: 'stotram_${controller.stotramId}', itemLabel: 'stotram'),
          );
        }
        
        final v = controller.verses[i - 1];
        final isActive = (i - 1) == controller.currentIndex.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: isActive ? AppColors.governmentBlue.withOpacity(0.3) : AppColors.governmentBlue.withOpacity(0.06),
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () => controller.goToVerse(i - 1),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 30, height: 30,
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.governmentBlue : AppColors.governmentBlue.withOpacity(0.06),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${v.verseNumber}', 
                                style: TextStyle(
                                  fontSize: 12, 
                                  fontWeight: FontWeight.bold, 
                                  color: isActive ? Colors.white : AppColors.governmentBlue
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (v.audioUrl != null && v.audioUrl!.isNotEmpty)
                            const Icon(Icons.volume_up_rounded, size: 18, color: AppColors.governmentBlue),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (v.textSanskrit != null)
                        Text(
                          v.textSanskrit!, 
                          style: const TextStyle(
                            fontSize: 18, 
                            fontWeight: FontWeight.bold, 
                            color: AppColors.textPrimary, 
                            fontFamily: 'NotoSansDevanagari', 
                            height: 1.6
                          ),
                        ),
                      if (v.textIast != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            v.textIast!, 
                            style: const TextStyle(
                              fontStyle: FontStyle.italic, 
                              fontSize: 14, 
                              color: AppColors.textTertiary,
                              height: 1.3
                            ),
                          ),
                        ),
                      if (controller.showTranslation.value) ...[
                        if (v.translationHindi != null && v.translationHindi!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'हिन्दी अनुवाद:',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFC27D38),
                              fontFamily: 'Outfit',
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED), 
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFFEDD5)),
                            ),
                            child: Text(
                              v.translationHindi!, 
                              style: const TextStyle(
                                fontSize: 14, 
                                color: Color(0xFF7C2D12),
                                fontFamily: 'NotoSansDevanagari',
                                height: 1.4
                              ),
                            ),
                          ),
                        ],
                        if (v.meaningPhrase != null && v.meaningPhrase!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'ENGLISH MEANING:',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.governmentBlue,
                              fontFamily: 'Outfit',
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.governmentBlue.withOpacity(0.04), 
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.governmentBlue.withOpacity(0.08)),
                            ),
                            child: Text(
                              v.meaningPhrase!, 
                              style: TextStyle(
                                fontSize: 13, 
                                color: AppColors.textSecondary,
                                fontFamily: 'Outfit',
                                height: 1.4
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
        border: Border(top: BorderSide(color: AppColors.governmentBlue.withOpacity(0.08))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Audio Check: Render player controls only if audio exists, else show a small info box
          Obx(() {
            if (!controller.hasAudio) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Audio coming soon',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB45309),
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: controller.previous, 
                  icon: const Icon(Icons.skip_previous_rounded, color: AppColors.governmentBlue, size: 28)
                ),
                const SizedBox(width: 10),
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: AppColors.governmentBlue, 
                    shape: BoxShape.circle
                  ),
                  child: Obx(() => IconButton(
                    onPressed: controller.togglePlay,
                    icon: Icon(controller.isPlaying.value ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 30),
                  )),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: controller.next, 
                  icon: const Icon(Icons.skip_next_rounded, color: AppColors.governmentBlue, size: 28)
                ),
              ],
            );
          }),
          const SizedBox(height: 8),
          Obx(() {
            final idx = controller.currentIndex.value + 1;
            final total = controller.stotram.value?.totalVerses ?? 0;
            return Text('Verse $idx of $total', style: const TextStyle(fontSize: 12, color: AppColors.textTertiary, fontFamily: 'Outfit', fontWeight: FontWeight.w500));
          }),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _chip('1×', controller.repetitionMode.value == 1, () => controller.setRepetition(1)),
              const SizedBox(width: 6),
              _chip('3×', controller.repetitionMode.value == 3, () => controller.setRepetition(3)),
              const SizedBox(width: 6),
              _chip('5×', controller.repetitionMode.value == 5, () => controller.setRepetition(5)),
              const SizedBox(width: 16),
              Obx(() => TextButton.icon(
                onPressed: controller.toggleTranslation,
                icon: Icon(controller.showTranslation.value ? Icons.visibility_rounded : Icons.visibility_off_rounded, size: 16),
                label: Text(controller.showTranslation.value ? 'Hide Translation' : 'Show Translation', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
                style: TextButton.styleFrom(foregroundColor: AppColors.governmentBlue),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.governmentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.governmentBlue.withOpacity(selected ? 0 : 0.3)),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, color: selected ? Colors.white : AppColors.governmentBlue, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
      ),
    );
  }
}
