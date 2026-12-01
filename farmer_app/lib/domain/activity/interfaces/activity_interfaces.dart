import '../entities/activity_entities.dart';
import '../entities/timeline_models.dart';
import '../entities/notification_entities.dart';
import '../entities/feed_entities.dart';
import '../entities/milestone_entities.dart';

abstract class IActivityRepository {
  Future<void> recordActivity(Activity activity);
  Future<Activity?> getActivity(String id);
  Future<List<Activity>> getUserActivities(String userId, {int limit = 20});
}

abstract class ITimelineRepository {
  Future<void> addToTimeline(TimelineEntry entry);
  Future<DharmaTimeline> getTimeline(String userId);
}

abstract class INotificationRepository {
  Future<void> saveNotification(Notification notification);
  Future<List<Notification>> getUnreadNotifications(String userId);
  Future<void> markAsRead(String notificationId);
  Future<void> savePreference(NotificationPreference preference);
  Future<NotificationPreference?> getPreference(String userId, String category);
}

abstract class IFeedRepository {
  Future<void> publishToFeed(FeedItem item);
  Future<List<FeedItem>> getFeedItems(String feedId, {int limit = 20});
}

abstract class IMilestoneRepository {
  Future<void> recordMilestone(MilestoneEvent milestone);
  Future<List<MilestoneEvent>> getMilestones(String userId);
}
