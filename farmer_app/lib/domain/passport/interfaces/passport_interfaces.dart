import '../entities/passport_entities.dart';

abstract class IPassportRepository {
  Future<PassportAggregate> getPassportForUser(String userId);
  Future<void> updateVisibility(String userId, ProfileVisibility visibility);
  Future<String> generateShareableLink(String userId, {String? type});
}

// Task 21.1 Phase 11: Orchestration Architecture

abstract class IPassportPlugin {
  String get pluginId;
  Future<PassportPluginData> getPluginData(String userId);
}

class PassportPluginData {
  final List<PassportOrganization> organizations;
  final List<PassportMembership> memberships;
  final List<PassportRole> roles;
  final List<PassportServiceProfile> serviceProfiles;
  final List<PassportBadge> badges;
  final List<PassportMilestone> milestones;
  final JourneyTrack? journeyTrack;
  final Map<String, dynamic> statistics;

  PassportPluginData({
    this.organizations = const [],
    this.memberships = const [],
    this.roles = const [],
    this.serviceProfiles = const [],
    this.badges = const [],
    this.milestones = const [],
    this.journeyTrack,
    this.statistics = const {},
  });
}
