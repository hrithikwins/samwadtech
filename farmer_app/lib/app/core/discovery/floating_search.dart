import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../../modules/discovery/views/search_sheet.dart';
import '../../modules/ask_dharma/views/ask_dharma_sheet.dart';

class FloatingSearchBar extends StatelessWidget {
  const FloatingSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.horizontalPadding,
        vertical: 8,
      ),
      child: Material(
        elevation: 0,
        borderRadius: BorderRadius.circular(AppRadius.searchBar),
        color: AppColors.white,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.searchBar),
          onTap: () => SearchSheet.show(),
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.searchBar),
              color: AppColors.searchBg,
              border: Border.all(color: AppColors.border.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.governmentBlue, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'search_dharma_graph'.tr,
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 24,
                  color: AppColors.border,
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => AskDharmaSheet.show(),
                  child: const Icon(
                    Icons.mic,
                    color: AppColors.governmentBlue,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
