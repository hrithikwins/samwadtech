import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../domain/passport/entities/passport_entities.dart';
import '../../../domain/passport/interfaces/passport_interfaces.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

class PassportService extends GetxService {
  static PassportService get to => Get.find();

  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final GetStorage _storage = GetStorage('passport_cache');

  final List<IPassportPlugin> _plugins = [];

  void registerPlugin(IPassportPlugin plugin) {
    if (!_plugins.any((p) => p.pluginId == plugin.pluginId)) {
      _plugins.add(plugin);
    }
  }

  Future<PassportAggregate> getPassport(String userId) async {
    // Phase 13: Aggressive caching & offline snapshot support
    final cachedData = _storage.read('passport_snapshot_$userId');

    try {
      final user = await _authRepo.getUserById(userId);
      if (user == null) {
        throw Exception('User not found');
      }

      // Aggregate data from plugins
      final List<PassportPluginData> pluginResults = [];
      for (final plugin in _plugins) {
        try {
          pluginResults.add(await plugin.getPluginData(userId));
        } catch (e) {
          print('Error fetching data from plugin ${plugin.pluginId}: $e');
        }
      }

      final level = _calculateDharmaLevel(user);
      final title = _deriveTitle(level, user);

      // Merge data
      final aggregate = PassportAggregate(
        userId: userId,
        summary: PassportSummary(
          name: user.name,
          level: level,
          title: title,
          memberSince: user.createdAt,
          primaryTradition: user.sampradaya,
          currentJourneyStage: _determineJourneyStage(level),
        ),
        identity: DharmaIdentity(
          organizations: [
            ...user.organizations.map((id) => PassportOrganization(id: id, name: 'Organization $id')),
            ...pluginResults.expand((r) => r.organizations),
          ],
          memberships: [
            ...user.memberships.map((m) => PassportMembership(organizationId: m, organizationName: 'Org $m', role: 'Member')),
            ...pluginResults.expand((r) => r.memberships),
          ],
          serviceProfiles: [
            ...user.serviceProfiles.map((s) => PassportServiceProfile(type: s)),
            ...pluginResults.expand((r) => r.serviceProfiles),
          ],
          roles: pluginResults.expand((r) => r.roles).toList(),
        ),
        achievements: AchievementShowcase(
          recentBadges: pluginResults.expand((r) => r.badges).toList(),
          milestones: pluginResults.expand((r) => r.milestones).toList(),
        ),
        timeline: [], // To be populated from activity engine
        statistics: _aggregateStatistics(user, pluginResults),
        recommendations: [
          PassportRecommendation(
            title: 'Join a Local Sangha',
            description: 'Connect with practitioners near you.',
            type: 'Community',
          ),
        ],
        journeyTracks: _generateJourneyTracks(user, pluginResults),
        completeness: _calculateCompleteness(user, pluginResults),
        resume: _generateResume(user, pluginResults),
        legacy: _calculateLegacy(user, pluginResults),
        updatedAt: DateTime.now(),
      );

      // Save to cache
      _storage.write('passport_snapshot_$userId', {
        'timestamp': DateTime.now().toIso8601String(),
        'user_name': user.name,
        'level': level.index,
        'xp': user.reputationXp,
      });

      return aggregate;
    } catch (e) {
      if (cachedData != null) {
        print('Offline snapshot available for $userId');
      }
      rethrow;
    }
  }

  DharmaLevel _calculateDharmaLevel(UserModel user) {
    final xp = user.reputationXp;
    if (xp > 10000) return DharmaLevel.communityBuilder;
    if (xp > 5000) return DharmaLevel.acharya;
    if (xp > 2500) return DharmaLevel.adhyayi;
    if (xp > 1000) return DharmaLevel.yatri;
    if (xp > 500) return DharmaLevel.sadhaka;
    if (xp > 100) return DharmaLevel.sevak;
    return DharmaLevel.explorer;
  }

  String _deriveTitle(DharmaLevel level, UserModel user) {
    if (user.role != 'SEEKER' && user.role.isNotEmpty) return user.role;
    return level.displayName;
  }

  String _determineJourneyStage(DharmaLevel level) {
    switch (level) {
      case DharmaLevel.explorer: return 'Spiritual Seeker';
      case DharmaLevel.sevak: return 'Dedicated Volunteer';
      case DharmaLevel.sadhaka: return 'Disciplined Practitioner';
      case DharmaLevel.yatri: return 'Sacred Traveler';
      case DharmaLevel.adhyayi: return 'Earnest Student';
      case DharmaLevel.acharya: return 'Wisdom Teacher';
      case DharmaLevel.communityBuilder: return 'Sangha Architect';
    }
  }

  JourneyStatistics _aggregateStatistics(UserModel user, List<PassportPluginData> results) {
    int orgs = user.organizations.length;
    double volHours = (user.progress['volunteer_hours'] ?? 0).toDouble();
    int templeVisits = user.progress['temple_visits'] ?? 0;
    int pilgrimages = user.progress['pilgrimages_completed'] ?? 0;
    int courses = user.progress['courses_completed'] ?? 0;
    int events = user.progress['events_attended'] ?? 0;

    for (var r in results) {
      orgs += r.organizations.length;
      volHours += (r.statistics['volunteer_hours'] ?? 0).toDouble();
      templeVisits += (r.statistics['temple_visits'] ?? 0) as int;
      pilgrimages += (r.statistics['pilgrimages_completed'] ?? 0) as int;
      courses += (r.statistics['courses_completed'] ?? 0) as int;
      events += (r.statistics['events_attended'] ?? 0) as int;
    }

    return JourneyStatistics(
      organizationsJoined: orgs,
      volunteerHours: volHours,
      templeVisits: templeVisits,
      pilgrimagesCompleted: pilgrimages,
      coursesCompleted: courses,
      eventsAttended: events,
    );
  }

  PassportCompleteness _calculateCompleteness(UserModel user, List<PassportPluginData> results) {
    final Map<String, bool> steps = {
      'Identity Complete': true,
      'Organizations Added': user.organizations.isNotEmpty,
      'Volunteer History Added': (user.progress['volunteer_hours'] ?? 0) > 0,
      'Pilgrimage History Added': (user.progress['pilgrimages_completed'] ?? 0) > 0,
      'Learning Added': (user.progress['courses_completed'] ?? 0) > 0,
      'Profile Verified': false,
    };

    int completed = steps.values.where((v) => v).length;
    return PassportCompleteness(
      percentage: completed / steps.length,
      steps: steps,
    );
  }

  DharmaResume _generateResume(UserModel user, List<PassportPluginData> results) {
    return DharmaResume(
      organizations: user.organizations.map((id) => PassportOrganization(id: id, name: 'Organization $id')).toList(),
      totalVolunteerHours: (user.progress['volunteer_hours'] ?? 0).toDouble(),
      pilgrimages: user.progress['pilgrimages_completed'] ?? 0,
      courses: user.progress['courses_completed'] ?? 0,
    );
  }

  Legacy _calculateLegacy(UserModel user, List<PassportPluginData> results) {
    final now = DateTime.now();
    final years = now.difference(user.createdAt).inDays / 365;

    return Legacy(
      yearsActive: years.floor(),
      totalImpactCount: (user.progress['people_helped'] ?? 0) as int,
      totalDonations: (user.progress['total_donations'] ?? 0).toDouble(),
    );
  }

  List<JourneyTrack> _generateJourneyTracks(UserModel user, List<PassportPluginData> results) {
    final tracks = results.map((r) => r.journeyTrack).whereType<JourneyTrack>().toList();

    // Add default tracks based on user progress if not provided by plugins
    if (!tracks.any((t) => t.title == 'Pilgrim')) {
      final visits = user.progress['temple_visits'] ?? 0;
      tracks.add(JourneyTrack(
        title: 'Pilgrim',
        currentLevel: (visits / 5).floor(),
        progress: (visits % 5) / 5.0,
        nextGoal: JourneyMilestone(
          title: 'Temple Explorer',
          description: '${5 - (visits % 5)} more visits for next level',
        ),
      ));
    }

    if (!tracks.any((t) => t.title == 'Volunteer')) {
      final hours = (user.progress['volunteer_hours'] ?? 0).toDouble();
      tracks.add(JourneyTrack(
        title: 'Volunteer',
        currentLevel: (hours / 10).floor(),
        progress: (hours % 10) / 10.0,
        nextGoal: JourneyMilestone(
          title: 'Seva Level ${(hours / 10).floor() + 2}',
          description: '${10 - (hours % 10)} more hours for Volunteer Level ${(hours / 10).floor() + 2}',
        ),
      ));
    }

    if (!tracks.any((t) => t.title == 'Learner')) {
      final courses = user.progress['courses_completed'] ?? 0;
      tracks.add(JourneyTrack(
        title: 'Learner',
        currentLevel: courses,
        progress: ((courses % 3) / 3.0).clamp(0.0, 1.0),
        nextGoal: JourneyMilestone(
          title: 'Gita Student',
          description: 'Complete 1 more course for Gita Student badge',
        ),
      ));
    }

    return tracks;
  }
}
