import '../value_objects/feed_values.dart';

class Feed {
  final String id;
  final String ownerId; // User slug or Organization ID
  final FeedSource source;
  final FeedAudience audience;

  Feed({
    required this.id,
    required this.ownerId,
    required this.source,
    required this.audience,
  });
}

class FeedItem {
  final String id;
  final String feedId;
  final String activityId;
  final DateTime publishedAt;
  final int priority;

  FeedItem({
    required this.id,
    required this.feedId,
    required this.activityId,
    required this.publishedAt,
    this.priority = 0,
  });
}
