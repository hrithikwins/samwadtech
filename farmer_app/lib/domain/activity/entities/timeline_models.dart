import 'activity_entities.dart';

class DharmaTimeline {
  final String userId;
  final List<TimelineSection> sections;

  DharmaTimeline({required this.userId, required this.sections});
}

class TimelineSection {
  final String title;
  final List<TimelineEntry> entries;
  final TimelineSummary? summary;

  TimelineSection({
    required this.title,
    required this.entries,
    this.summary,
  });
}

class TimelineMilestone {
  final String id;
  final String activityId;
  final String title;
  final String description;
  final DateTime achievedAt;

  TimelineMilestone({
    required this.id,
    required this.activityId,
    required this.title,
    required this.description,
    required this.achievedAt,
  });
}

class TimelineSummary {
  final int activityCount;
  final int milestoneCount;
  final Map<String, int> sourceBreakdown;

  TimelineSummary({
    required this.activityCount,
    required this.milestoneCount,
    required this.sourceBreakdown,
  });
}
