import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../values/localization_controller.dart';

class LanguageSelectionSheet extends StatelessWidget {
  const LanguageSelectionSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LocalizationController>();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'language'.tr,
              style: AppTheme.headlineStyle.copyWith(fontSize: 20),
            ),
          ),
          const SizedBox(height: 16),
          _buildLanguageItem(
            label: 'english'.tr,
            code: 'en_US',
            controller: controller,
          ),
          _buildLanguageItem(
            label: 'hindi'.tr,
            code: 'hi_IN',
            controller: controller,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildLanguageItem({
    required String label,
    required String code,
    required LocalizationController controller,
  }) {
    return Obx(
      () => ListTile(
        title: Text(
          label,
          style: AppTheme.bodyStyle.copyWith(
            fontWeight:
                controller.currentLocale.value == code
                    ? FontWeight.bold
                    : FontWeight.normal,
          ),
        ),
        trailing:
            controller.currentLocale.value == code
                ? const Icon(Icons.check, color: AppColors.libertyGreen)
                : null,
        onTap: () {
          controller.updateLanguage(code);
          Get.back();
        },
      ),
    );
  }
}
