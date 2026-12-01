class ActivityCreated {
  final String activityId;
  final String actorId;
  final String type;

  ActivityCreated({
    required this.activityId,
    required this.actorId,
    required this.type,
  });
}

class TimelineUpdated {
  final String userId;
  final String entryId;

  TimelineUpdated({
    required this.userId,
    required this.entryId,
  });
}

class NotificationCreated {
  final String notificationId;
  final String userId;

  NotificationCreated({
    required this.notificationId,
    required this.userId,
  });
}

class NotificationDelivered {
  final String notificationId;
  final String channel;

  NotificationDelivered({
    required this.notificationId,
    required this.channel,
  });
}

class MilestoneRecorded {
  final String milestoneId;
  final String userId;

  MilestoneRecorded({
    required this.milestoneId,
    required this.userId,
  });
}

class FeedItemPublished {
  final String feedItemId;
  final String feedId;

  FeedItemPublished({
    required this.feedItemId,
    required this.feedId,
  });
}
