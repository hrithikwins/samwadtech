import 'package:get/get.dart';
import '../models/organization_hub_models.dart';
import '../repositories/organization_repository.dart';
import '../repositories/temple_repository.dart';
import '../repositories/event_repository.dart';
import '../repositories/volunteer_repository.dart';
import '../repositories/community_repository.dart';
import '../repositories/gurukul_repository.dart';
import '../repositories/contribution_repository.dart';

class OrganizationAggregateService extends GetxService {
  static OrganizationAggregateService get to => Get.find();
  final OrganizationRepository _orgRepo = OrganizationRepository();
  final TempleRepository _templeRepo = TempleRepository();
  final EventRepository _eventRepo = EventRepository();
  final VolunteerRepository _volunteerRepo = VolunteerRepository();
  final CommunityRepository _communityRepo = CommunityRepository();
  final GurukulRepository _gurukulRepo = GurukulRepository();
  final ContributionRepository _contributionRepo = ContributionRepository();

  Future<OrganizationHubData> getOrganizationHubData(String orgId) async {
    // In a real app, these would be fetched in parallel
    final orgDetails = await _orgRepo.getOrgDetails(orgId);
    final templeDetails = await _templeRepo.getTempleDetails(orgId);

    // Fallback logic to reuse existing Mandirs/Organizations
    final name = orgDetails?['name'] ?? templeDetails?['name'] ?? 'Unknown Organization';
    final description = orgDetails?['history'] ?? templeDetails?['description'] ?? '';
    final location = templeDetails != null
        ? '${templeDetails['city']}, ${templeDetails['state']}'
        : (orgDetails?['contact'] ?? 'Unknown Location');

    // Fetch associated data using enhanced repositories
    final members = await _orgRepo.getOrgMembers(orgId);
    final volunteers = await _orgRepo.getOrgVolunteers(orgId);
    final teachers = await _orgRepo.getOrgTeachers(orgId);

    // Activity Engine integration
    final activities = await _communityRepo.getCommunityHighlights(orgId);

    // Event Engine integration
    final events = await _eventRepo.getEventsByOrg(orgId);

    // Volunteer Engine integration
    final opportunities = await _volunteerRepo.getOpportunitiesByOrg(orgId);

    // Learning Engine integration
    final programs = await _gurukulRepo.getProgramsByOrg(orgId);

    // Pilgrimage Engine integration
    final pilgrimages = await _templeRepo.getAssociatedPilgrimages(orgId);

    // Contribution Engine integration
    final contributions = await _contributionRepo.getOrgContributions(orgId);

    return OrganizationHubData(
      id: orgId,
      name: name,
      description: description,
      tradition: templeDetails?['lineage'] ?? 'Dharmic',
      location: location,
      isVerified: true,
      memberCount: members.length,
      volunteerCount: volunteers.length,
      members: members,
      volunteers: volunteers,
      teachers: teachers,
      activities: activities,
      events: events,
      volunteerOpportunities: opportunities,
      learningPrograms: programs,
      pilgrimages: pilgrimages,
      contributions: contributions,
      logoUrl: templeDetails?['imageUrl'] as String?,
      coverUrl: (templeDetails?['coverUrl'] ?? templeDetails?['imageUrl']) as String?,
    );
  }
}
