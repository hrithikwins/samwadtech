import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../discovery/controllers/discovery_controller.dart';
import '../../discovery/views/search_sheet.dart';

class AskDharmaSheet extends StatelessWidget {
  const AskDharmaSheet({super.key});

  static void show() {
    Get.bottomSheet(
      const AskDharmaSheet(),
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.8,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.heritageBrownLight.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(Icons.mic, color: AppColors.templeGold, size: 28),
                  const SizedBox(width: 12),
                  Text('Ask Dharma Graph', style: AppTheme.headlineStyle.copyWith(fontSize: 24)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Speak or tap a suggestion',
                style: AppTheme.labelStyle.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 24),

              // Suggestions
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    _suggestionTile(Icons.temple_hindu, 'Nearby Hanuman temples'),
                    _suggestionTile(Icons.schedule, 'Evening arati near me'),
                    _suggestionTile(Icons.volunteer_activism, 'Volunteer opportunities'),
                    _suggestionTile(Icons.menu_book, 'Bhagavad Gita study circles'),
                    _suggestionTile(Icons.event, 'Festivals this week'),
                    _suggestionTile(Icons.people, 'Satsang gatherings'),
                    _suggestionTile(Icons.school, 'Sanskrit classes'),
                    _suggestionTile(Icons.flight, 'Pilgrimage packages'),
                  ],
                ),
              ),

              // Mic button
              const SizedBox(height: 16),
              Center(
                child: Material(
                  elevation: 4,
                  shape: const CircleBorder(),
                  color: AppColors.templeGold,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () {
                      Get.back();
                      SearchSheet.show();
                    },
                    child: Container(
                      width: 64,
                      height: 64,
                      child: const Icon(Icons.mic, color: Colors.white, size: 28),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _suggestionTile(IconData icon, String text) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () {
        Get.back();
        final controller = Get.isRegistered<DiscoveryController>()
            ? Get.find<DiscoveryController>()
            : Get.put(DiscoveryController());
        controller.search(text);
        SearchSheet.show();
      },
      child: Row(
        children: [
          Icon(icon, color: AppColors.templeGold, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Text(text, style: AppTheme.bodyStyle.copyWith(fontSize: 15)),
          ),
          Icon(Icons.chevron_right, color: AppColors.heritageBrownLight, size: 20),
        ],
      ),
    );
  }
}
