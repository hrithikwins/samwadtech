import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../modules/root/controllers/root_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'notification_bell.dart';

class DharmaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;
  final bool showDrawer;
  final bool showNotification;

  const DharmaAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = true,
    this.showDrawer = false,
    this.showNotification = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: AppTheme.headlineStyle.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.governmentBlue,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(
          color: AppColors.border,
          height: 1.0,
        ),
      ),
      backgroundColor: AppColors.cream,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      leading: showDrawer
          ? IconButton(
              icon: const Icon(Icons.menu, color: AppColors.heritageBrown),
              onPressed: () {
                try {
                  Get.find<RootController>().openDrawer();
                } catch (_) {
                  Scaffold.of(context).openDrawer();
                }
              },
            )
          : (showBackButton
              ? IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.heritageBrown),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : null),
      actions: [
        if (showNotification) const NotificationBell(),
        ...?actions,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
