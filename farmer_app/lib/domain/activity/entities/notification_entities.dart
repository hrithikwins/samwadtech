import '../value_objects/notification_values.dart';

class Notification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationCategory category;
  final NotificationPriority priority;
  final String? activityId;
  final Map<String, dynamic> data;
  final bool isRead;
  final DateTime createdAt;

  Notification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.category,
    this.priority = NotificationPriority.normal,
    this.activityId,
    this.data = const {},
    this.isRead = false,
    required this.createdAt,
  });
}

class NotificationPreference {
  final String userId;
  final NotificationCategory category;
  final List<NotificationDeliveryRule> rules;

  NotificationPreference({
    required this.userId,
    required this.category,
    required this.rules,
  });
}

class NotificationSubscription {
  final String userId;
  final String topic; // e.g. "temple_123_updates"
  final NotificationCategory category;

  NotificationSubscription({
    required this.userId,
    required this.topic,
    required this.category,
  });
}
