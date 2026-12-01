import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/notification_service.dart';
import '../../modules/profile/views/notification_view.dart';
import '../theme/app_colors.dart';

class NotificationBell extends StatelessWidget {
  final double iconSize;
  final Color? color;

  const NotificationBell({
    super.key,
    this.iconSize = 22,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final service = Get.find<NotificationService>();
    return Obx(
      () => Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: () => Get.to(() => const NotificationView()),
            icon: Icon(
              Icons.notifications_outlined,
              color: color ?? AppColors.heritageBrown,
              size: iconSize,
            ),
          ),
          if (service.unreadCount.value > 0)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                child: Text(
                  '${service.unreadCount.value}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
