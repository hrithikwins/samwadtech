enum NotificationCategory {
  system,
  templeUpdate,
  volunteerOpportunity,
  course,
  pilgrimage,
  donation,
  community,
  achievement,
}

enum NotificationPriority {
  low,
  normal,
  high,
  urgent,
}

enum NotificationChannel {
  inApp,
  push,
  email,
  sms,
  whatsapp,
}

class NotificationDeliveryRule {
  final NotificationChannel channel;
  final bool enabled;
  final String? schedule; // e.g. "immediate", "daily_digest"

  NotificationDeliveryRule({
    required this.channel,
    this.enabled = true,
    this.schedule,
  });
}
