import 'package:dharma_kendra/domain/services/entities/provider_organization_relationship.dart';
import 'package:dharma_kendra/domain/services/entities/provider_verification.dart';
import 'package:dharma_kendra/app/data/models/achievement_models.dart';
import 'package:dharma_kendra/app/data/models/reputation_models.dart';

class ProfessionalIdentity {
  final List<String> roles; // Astrologer, Pandit, Yoga Teacher, etc.
  final String primaryRole;

  ProfessionalIdentity({required this.roles, required this.primaryRole});
}

class ProfessionalJourney {
  final DateTime startedPracticeAt;
  final List<JourneyMilestone> professionalMilestones;

  ProfessionalJourney({
    required this.startedPracticeAt,
    this.professionalMilestones = const [],
  });
}

class JourneyMilestone {
  final String title;
  final DateTime date;
  final String description;

  JourneyMilestone({
    required this.title,
    required this.date,
    required this.description,
  });
}

class Lineage {
  final String? tradition; // e.g., Advaita Vedanta
  final String? sampradaya; // e.g., Gaudiya
  final String? guru;
  final String? institution;
  final List<String> teacherLineage;

  Lineage({
    this.tradition,
    this.sampradaya,
    this.guru,
    this.institution,
    this.teacherLineage = const [],
  });
}

class TeachingProfile {
  final List<dynamic> courses;
  final List<dynamic> programs;
  final int totalStudents;
  final int studyCirclesLed;
  final int workshopsConducted;

  TeachingProfile({
    this.courses = const [],
    this.programs = const [],
    this.totalStudents = 0,
    this.studyCirclesLed = 0,
    this.workshopsConducted = 0,
  });
}

class ServiceRecord {
  final int consultationsCompleted;
  final int eventsHosted;
  final int volunteerHours;
  final int communityServiceProjects;

  ServiceRecord({
    this.consultationsCompleted = 0,
    this.eventsHosted = 0,
    this.volunteerHours = 0,
    this.communityServiceProjects = 0,
  });
}

class TrustProfile {
  final List<ProviderVerification> verifications;
  final List<ProviderOrganizationRelationship> affiliations;
  final int yearsActive;
  final List<String> certificates;
  final List<String> recognitions;

  TrustProfile({
    this.verifications = const [],
    this.affiliations = const [],
    this.yearsActive = 0,
    this.certificates = const [],
    this.recognitions = const [],
  });
}

class ProfessionalTimelineEvent {
  final String title;
  final String category; // Organization, Teaching, Event, Recognition
  final DateTime date;
  final String? description;

  ProfessionalTimelineEvent({
    required this.title,
    required this.category,
    required this.date,
    this.description,
  });
}

class ProviderAggregate {
  final String userId;
  final String name;
  final String imageUrl;
  final ProfessionalIdentity identity;
  final Lineage lineage;
  final ProfessionalJourney journey;
  final TeachingProfile teaching;
  final ServiceRecord service;
  final TrustProfile trust;
  final List<ProfessionalTimelineEvent> timeline;
  final List<UserAchievement> achievements;
  final ReputationProfile? reputation;
  final List<dynamic> upcomingEvents;
  final List<String> languages;
  final String location;

  ProviderAggregate({
    required this.userId,
    required this.name,
    required this.imageUrl,
    required this.identity,
    required this.lineage,
    required this.journey,
    required this.teaching,
    required this.service,
    required this.trust,
    this.timeline = const [],
    this.achievements = const [],
    this.reputation,
    this.upcomingEvents = const [],
    this.languages = const [],
    this.location = '',
  });

  // For decoupled Passport consumption
  ProfessionalSummary get summary => ProfessionalSummary(
    userId: userId,
    name: name,
    primaryRole: identity.primaryRole,
    dharmaLevel: 'Acharya', // Calculated or fetched
    reputationXp: reputation?.totalReputation ?? 0,
    verificationCount: trust.verifications.length,
    affiliationCount: trust.affiliations.length,
  );
}

class ProfessionalSummary {
  final String userId;
  final String name;
  final String primaryRole;
  final String dharmaLevel;
  final int reputationXp;
  final int verificationCount;
  final int affiliationCount;

  ProfessionalSummary({
    required this.userId,
    required this.name,
    required this.primaryRole,
    required this.dharmaLevel,
    required this.reputationXp,
    required this.verificationCount,
    required this.affiliationCount,
  });
}
