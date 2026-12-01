import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import 'language_selection_sheet.dart';

class LanguageChangeFAB extends StatelessWidget {
  const LanguageChangeFAB({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: null,
      onPressed: () {
        Get.bottomSheet(
          const LanguageSelectionSheet(),
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
        );
      },
      backgroundColor: AppColors.governmentBlue,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: const Icon(Icons.language, color: AppColors.white, size: 28),
    );
  }
}
