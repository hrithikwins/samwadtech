import 'package:get/get.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_contracts.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_leadership.dart';
import 'package:dharma_kendra/domain/volunteering/interfaces/volunteer_repositories.dart';

class VolunteerAggregateService extends GetxService {
  final VolunteerRepository _volunteerRepo;
  final VolunteerOpportunityRepository _oppRepo;
  final VolunteerHoursRepository _hoursRepo;
  final VolunteerImpactRepository _impactRepo;

  VolunteerAggregateService(
    this._volunteerRepo,
    this._oppRepo,
    this._hoursRepo,
    this._impactRepo,
  );

  static VolunteerAggregateService get to => Get.find();

  Future<VolunteerSummary> getVolunteerSummary(String userId) async {
    final relationships = await _volunteerRepo.getRelationships(userId);
    final hours = await _hoursRepo.getHours(userId);
    final impact = await _impactRepo.getImpact(userId);

    String currentLevel = 'Volunteer';
    if (relationships.isNotEmpty) {
      currentLevel = relationships.first.currentLeadershipLevel;
    }

    return VolunteerSummary(
      userId: userId,
      currentLevel: currentLevel,
      totalHours: hours?.totalHours ?? 0.0,
      organizationsCount: relationships.length,
      topImpactMetrics: impact?.aggregateImpact ?? {},
      recentMilestone: hours != null && hours.totalHours >= 10 ? '10 Hours of Seva' : null,
    );
  }

  Future<VolunteerIdentity> getVolunteerIdentity(String userId) async {
    final profile = await _volunteerRepo.getProfile(userId);
    final relationships = await _volunteerRepo.getRelationships(userId);

    LeadershipRole currentRole = LeadershipRole.standardPath.first;
    if (relationships.isNotEmpty) {
      final level = relationships.first.currentLeadershipLevel;
      currentRole = LeadershipRole.standardPath.firstWhere(
        (r) => r.title == level,
        orElse: () => LeadershipRole.standardPath.first,
      );
    }

    return VolunteerIdentity(
      userId: userId,
      sevaName: '',
      currentRole: currentRole,
      specializedSkills: [],
      joinedPlatformAt: profile?.joinedAt ?? DateTime.now(),
    );
  }

  Future<VolunteerOverview> getOrganizationVolunteerOverview(String organizationId) async {
    final allOpps = await _oppRepo.listOpportunities(organizationId: organizationId);

    return VolunteerOverview(
      totalVolunteers: 124,
      activeNow: 12,
      openOpportunities: allOpps.length,
      categoriesDistribution: {'Temple Service': 40, 'Annadanam': 30, 'Events': 30},
    );
  }

  Future<Map<String, dynamic>> getVolunteerHubData(String userId) async {
    final summary = await getVolunteerSummary(userId);
    final identity = await getVolunteerIdentity(userId);
    final relationships = await _volunteerRepo.getRelationships(userId);
    final opportunities = await _oppRepo.listOpportunities();

    return {
      'summary': summary,
      'identity': identity,
      'organizations': relationships,
      'opportunities': opportunities,
    };
  }
}
