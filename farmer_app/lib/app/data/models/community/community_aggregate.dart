import 'package:dharma_kendra/domain/community/entities/community.dart';
import 'package:dharma_kendra/domain/community/entities/community_member.dart';
import 'package:dharma_kendra/domain/community/entities/community_metrics.dart';
import 'package:dharma_kendra/domain/community/entities/community_milestone.dart';
import 'package:dharma_kendra/domain/community/entities/community_hardened.dart';
import 'package:dharma_kendra/domain/events/entities/event.dart';
import 'package:dharma_kendra/domain/learning/entities/learning_core.dart';
import 'package:dharma_kendra/domain/activity/entities/activity_entities.dart';
import 'package:dharma_kendra/domain/achievements/entities/achievement.dart';

class CommunityAggregate {
  final Community community;
  final List<CommunityMember> members;
  final CommunityMetrics metrics;
  final List<Event> upcomingEvents;
  final List<LearningProgram> learningPrograms;
  final List<Activity> recentActivities;
  final List<Achievement> communityAchievements;

  // Hardened fields
  final List<CommunityMilestone> milestones;
  final CommunityHealth health;
  final List<CommunityContribution> recentContributions;

  CommunityAggregate({
    required this.community,
    required this.members,
    required this.metrics,
    this.upcomingEvents = const [],
    this.learningPrograms = const [],
    this.recentActivities = const [],
    this.communityAchievements = const [],
    this.milestones = const [],
    required this.health,
    this.recentContributions = const [],
  });
}
