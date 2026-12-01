import 'package:get/get.dart';
import '../models/provider_aggregate.dart';
import '../../../domain/services/entities/provider_organization_relationship.dart';
import '../../../domain/services/entities/provider_verification.dart';
import '../models/achievement_models.dart';
import '../models/reputation_models.dart';

import 'database_service.dart';

class ProviderAggregateService extends GetxService {
  static ProviderAggregateService get to => Get.find();
  final DatabaseService _db = DatabaseService.to;

  Future<ProviderAggregateService> init() async => this;

  Future<ProviderAggregate> getProviderAggregate(String userId) async {
    final now = DateTime.now();
    String name = 'Vedic Scholar';
    String location = 'Varanasi, India';
    String imageUrl = '';
    List<String> languages = ['Sanskrit', 'Hindi'];
    int reputation = 0;
    String tradition = 'Sanatana Dharma';
    String guru = '';

    try {
      final rows = await _db.crudGet('dharma_users', queryParams: {'id': userId});
      if (rows.isNotEmpty) {
        final col = rows.first.toColumnMap();
        name = col['name']?.toString() ?? col['username']?.toString() ?? 'Vedic Scholar';
        location = [col['city'], col['state']].where((e) => e != null && e.toString().isNotEmpty).join(', ');
        if (location.isEmpty) location = col['country']?.toString() ?? 'India';
        imageUrl = col['photo_url']?.toString() ?? col['avatar_url']?.toString() ?? '';
        final rawLangs = col['languages_spoken'];
        if (rawLangs is List && rawLangs.isNotEmpty) {
          languages = rawLangs.map((e) => e.toString()).toList();
        }
        reputation = int.tryParse(col['reputation_xp']?.toString() ?? '0') ?? 0;
        guru = col['guru_name']?.toString() ?? '';
      }
    } catch (_) {}

    return ProviderAggregate(
      userId: userId,
      name: name,
      imageUrl: imageUrl,
      location: location,
      languages: languages,
      identity: ProfessionalIdentity(
        roles: ['Scholar'],
        primaryRole: 'Scholar',
      ),
      lineage: Lineage(
        tradition: tradition,
        sampradaya: 'Vedic',
        guru: guru,
        institution: '',
        teacherLineage: [],
      ),
      journey: ProfessionalJourney(
        startedPracticeAt: now,
        professionalMilestones: [],
      ),
      teaching: TeachingProfile(
        totalStudents: 0,
        studyCirclesLed: 0,
        workshopsConducted: 0,
        courses: [],
      ),
      service: ServiceRecord(
        consultationsCompleted: 0,
        eventsHosted: 0,
        volunteerHours: 0,
        communityServiceProjects: 0,
      ),
      trust: TrustProfile(
        yearsActive: 1,
        verifications: [],
        affiliations: [],
        certificates: [],
        recognitions: [],
      ),
      timeline: [],
      achievements: [],
      reputation: ReputationProfile(
        userId: userId,
        totalReputation: reputation,
      ),
    );
  }
}
