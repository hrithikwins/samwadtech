import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

class DharmaSearchBar extends StatelessWidget {
  final String? hintText;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool autoFocus;
  final Widget? trailing;

  const DharmaSearchBar({
    super.key,
    this.hintText,
    this.onTap,
    this.onSubmitted,
    this.onChanged,
    this.controller,
    this.autoFocus = false,
    this.trailing,
  });

  static void navigate(String query) {
    Get.toNamed('/search', arguments: query);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.searchBg,
          borderRadius: BorderRadius.circular(AppRadius.searchBar),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: TextField(
          controller: controller,
          autofocus: autoFocus,
          readOnly: onTap != null,
          onTap: onTap,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textAlignVertical: TextAlignVertical.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: hintText ?? 'search_dharma_graph'.tr,
            hintStyle: TextStyle(
              color: AppColors.textTertiary,
              fontSize: 16,
            ),
            prefixIcon: const Icon(
              Icons.search,
              color: AppColors.governmentBlue,
              size: 22,
            ),
            suffixIcon: trailing,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }
}
