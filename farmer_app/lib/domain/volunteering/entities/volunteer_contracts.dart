import '../entities/volunteer_leadership.dart';

class VolunteerSummary {
  final String userId;
  final String currentLevel;
  final double totalHours;
  final int organizationsCount;
  final Map<String, double> topImpactMetrics;
  final String? recentMilestone;

  VolunteerSummary({
    required this.userId,
    required this.currentLevel,
    required this.totalHours,
    required this.organizationsCount,
    required this.topImpactMetrics,
    this.recentMilestone,
  });
}

class VolunteerIdentity {
  final String userId;
  final String? sevaName; // Optional spiritual or seva-specific name
  final LeadershipRole currentRole;
  final List<String> specializedSkills;
  final DateTime joinedPlatformAt;

  VolunteerIdentity({
    required this.userId,
    this.sevaName,
    required this.currentRole,
    required this.specializedSkills,
    required this.joinedPlatformAt,
  });
}

class VolunteerMilestone {
  final String id;
  final String title;
  final String description;
  final DateTime achievedAt;
  final String icon;

  VolunteerMilestone({
    required this.id,
    required this.title,
    required this.description,
    required this.achievedAt,
    required this.icon,
  });
}

class VolunteerOverview {
  final int totalVolunteers;
  final int activeNow;
  final int openOpportunities;
  final Map<String, int> categoriesDistribution;

  VolunteerOverview({
    required this.totalVolunteers,
    required this.activeNow,
    required this.openOpportunities,
    required this.categoriesDistribution,
  });
}
