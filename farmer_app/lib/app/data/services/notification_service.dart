import 'package:get/get.dart';

class NotificationService extends GetxService {
  final notifications = <Map<String, dynamic>>[].obs;
  final unreadCount = 0.obs;

  Future<NotificationService> init() async {
    notifications.value = [];
    unreadCount.value = 0;
    return this;
  }

  void addNotification(String title, String body, String type) {
    notifications.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': title,
      'body': body,
      'time': 'Just now',
      'type': type,
    });
    unreadCount.value++;
  }

  void markAllRead() {
    unreadCount.value = 0;
  }
}
