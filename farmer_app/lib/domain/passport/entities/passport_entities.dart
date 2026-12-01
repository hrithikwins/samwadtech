import '../../activity/entities/activity_entities.dart';

enum DharmaLevel {
  explorer,
  sevak,
  sadhaka,
  yatri,
  adhyayi,
  acharya,
  communityBuilder;

  String get displayName {
    switch (this) {
      case DharmaLevel.explorer: return 'Explorer';
      case DharmaLevel.sevak: return 'Sevak';
      case DharmaLevel.sadhaka: return 'Sadhaka';
      case DharmaLevel.yatri: return 'Yatri';
      case DharmaLevel.adhyayi: return 'Adhyayi';
      case DharmaLevel.acharya: return 'Acharya';
      case DharmaLevel.communityBuilder: return 'Community Builder';
    }
  }
}

enum ProfileVisibility {
  private,
  friends,
  community,
  public;
}

class PassportAggregate {
  final String userId;
  final PassportSummary summary;
  final DharmaIdentity identity;
  final AchievementShowcase achievements;
  final List<Activity> timeline;
  final JourneyStatistics statistics;
  final List<PassportRecommendation> recommendations;
  final List<JourneyTrack> journeyTracks;
  final PassportCompleteness completeness;
  final DharmaResume resume;
  final Legacy legacy;
  final ProfileVisibility visibility;
  final DateTime updatedAt;

  PassportAggregate({
    required this.userId,
    required this.summary,
    required this.identity,
    required this.achievements,
    required this.timeline,
    required this.statistics,
    required this.recommendations,
    required this.journeyTracks,
    required this.completeness,
    required this.resume,
    required this.legacy,
    this.visibility = ProfileVisibility.private,
    required this.updatedAt,
  });
}

class PassportSummary {
  final String name;
  final String? profilePhotoUrl;
  final DharmaLevel level;
  final String title;
  final DateTime memberSince;
  final String? primaryTradition;
  final String currentJourneyStage;

  PassportSummary({
    required this.name,
    this.profilePhotoUrl,
    required this.level,
    required this.title,
    required this.memberSince,
    this.primaryTradition,
    required this.currentJourneyStage,
  });
}

class DharmaIdentity {
  final List<PassportOrganization> organizations;
  final List<PassportMembership> memberships;
  final List<PassportRole> roles;
  final List<PassportServiceProfile> serviceProfiles;

  DharmaIdentity({
    this.organizations = const [],
    this.memberships = const [],
    this.roles = const [],
    this.serviceProfiles = const [],
  });
}

class PassportOrganization {
  final String id;
  final String name;
  final String? logoUrl;

  PassportOrganization({required this.id, required this.name, this.logoUrl});
}

class PassportMembership {
  final String organizationId;
  final String organizationName;
  final String role;

  PassportMembership({required this.organizationId, required this.organizationName, required this.role});
}

class PassportRole {
  final String title;
  final String context; // e.g. ISKCON

  PassportRole({required this.title, required this.context});
}

class PassportServiceProfile {
  final String type; // e.g. Astrologer, Yoga Teacher
  final String? verificationStatus;

  PassportServiceProfile({required this.type, this.verificationStatus});
}

class AchievementShowcase {
  final List<PassportBadge> recentBadges;
  final List<PassportMilestone> milestones;

  AchievementShowcase({this.recentBadges = const [], this.milestones = const []});
}

class PassportBadge {
  final String id;
  final String name;
  final String imageUrl;
  final DateTime awardedAt;

  PassportBadge({required this.id, required this.name, required this.imageUrl, required this.awardedAt});
}

class PassportMilestone {
  final String title;
  final DateTime achievedAt;

  PassportMilestone({required this.title, required this.achievedAt});
}

class JourneyStatistics {
  final int organizationsJoined;
  final double volunteerHours;
  final int templeVisits;
  final int pilgrimagesCompleted;
  final int coursesCompleted;
  final int eventsAttended;
  final double totalContributions;

  JourneyStatistics({
    this.organizationsJoined = 0,
    this.volunteerHours = 0,
    this.templeVisits = 0,
    this.pilgrimagesCompleted = 0,
    this.coursesCompleted = 0,
    this.eventsAttended = 0,
    this.totalContributions = 0,
  });
}

class PassportRecommendation {
  final String title;
  final String description;
  final String type; // Join Organization, Attend Event, etc.
  final String? actionUrl;

  PassportRecommendation({
    required this.title,
    required this.description,
    required this.type,
    this.actionUrl,
  });
}

// Deepening Models for Task 21.1

class JourneyTrack {
  final String title; // Pilgrim, Volunteer, Learner, etc.
  final int currentLevel;
  final double progress; // 0.0 to 1.0
  final List<JourneyMilestone> milestones;
  final JourneyMilestone? nextGoal;

  JourneyTrack({
    required this.title,
    required this.currentLevel,
    required this.progress,
    this.milestones = const [],
    this.nextGoal,
  });
}

class JourneyMilestone {
  final String title;
  final String description;
  final DateTime? achievedAt;
  final bool isAchieved;

  JourneyMilestone({
    required this.title,
    required this.description,
    this.achievedAt,
    this.isAchieved = false,
  });
}

class PassportCompleteness {
  final double percentage; // 0.0 to 1.0
  final Map<String, bool> steps;

  PassportCompleteness({required this.percentage, this.steps = const {}});
}

class DharmaResume {
  final List<PassportOrganization> organizations;
  final List<PassportBadge> achievements;
  final double totalVolunteerHours;
  final int pilgrimages;
  final int courses;

  DharmaResume({
    this.organizations = const [],
    this.achievements = const [],
    this.totalVolunteerHours = 0,
    this.pilgrimages = 0,
    this.courses = 0,
  });
}

class Legacy {
  final int yearsActive;
  final int totalImpactCount; // People helped, students taught, etc.
  final double totalDonations;

  Legacy({
    this.yearsActive = 0,
    this.totalImpactCount = 0,
    this.totalDonations = 0,
  });
}
