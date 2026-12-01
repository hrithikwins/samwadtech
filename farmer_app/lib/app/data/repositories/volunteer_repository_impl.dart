import 'package:dharma_kendra/domain/volunteering/entities/volunteer_profile.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_opportunity.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_hours.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_impact.dart';
import 'package:dharma_kendra/domain/volunteering/interfaces/volunteer_repositories.dart';
import 'package:dharma_kendra/app/data/services/database_service.dart';

class VolunteerRepositoryImpl implements VolunteerRepository {
  final DatabaseService _db = DatabaseService.to;

  @override
  Future<VolunteerProfile?> getProfile(String userId) async {
    final result = await _db.crudGet('volunteer_profiles', queryParams: {'user_id': userId});

    if (result.isEmpty) return null;

    final row = result.first;
    final col = row.toColumnMap();
    final rawInterests = col['interests'] ?? row[2];
    return VolunteerProfile(
      userId: (col['user_id'] ?? row[0]).toString(),
      bio: (col['bio'] ?? row[1]).toString(),
      interests: (rawInterests as List?)?.map((e) => e.toString()).toList() ?? [],
      joinedAt: DateTime.tryParse((col['joined_at'] ?? row[3]).toString()) ?? DateTime.now(),
    );
  }

  @override
  Future<void> saveProfile(VolunteerProfile profile) async {
    final existing = await _db.crudGet('volunteer_profiles', queryParams: {'user_id': profile.userId});
    if (existing.isNotEmpty) {
      final id = existing.first.toColumnMap()['id'] ?? existing.first[0];
      await _db.crudUpdate('volunteer_profiles', (id ?? profile.userId).toString(), {
        'bio': profile.bio,
        'interests': profile.interests,
      });
    } else {
      await _db.crudCreate('volunteer_profiles', {
        'user_id': profile.userId,
        'bio': profile.bio,
        'interests': profile.interests,
        'joined_at': profile.joinedAt.toIso8601String(),
      });
    }
  }

  @override
  Future<List<VolunteerRelationship>> getRelationships(String userId) async {
    final result = await _db.crudGet('volunteer_relationships', queryParams: {'user_id': userId});

    return result.map((row) {
      final col = row.toColumnMap();
      return VolunteerRelationship(
        userId: (col['user_id'] ?? row[0]).toString(),
        organizationId: (col['organization_id'] ?? row[1]).toString(),
        joinDate: DateTime.tryParse((col['join_date'] ?? row[2]).toString()) ?? DateTime.now(),
        lastActiveDate: col['last_active_date'] != null ? DateTime.tryParse(col['last_active_date'].toString()) : null,
        status: (col['status'] ?? row[3]).toString(),
        rolesHeld: [],
        eventsSupported: [],
        totalHours: double.tryParse((col['total_hours'] ?? row[4]).toString()) ?? 0.0,
        impactSummary: '',
        recognitions: [],
        currentLeadershipLevel: (col['leadership_level'] ?? row[5]).toString(),
      );
    }).toList();
  }

  @override
  Future<void> addRelationship(VolunteerRelationship relationship) async {
    final existing = await _db.crudGet('volunteer_relationships', queryParams: {
      'user_id': relationship.userId,
      'organization_id': relationship.organizationId,
    });
    if (existing.isEmpty) {
      await _db.crudCreate('volunteer_relationships', {
        'user_id': relationship.userId,
        'organization_id': relationship.organizationId,
        'join_date': relationship.joinDate.toIso8601String(),
        'status': relationship.status,
        'total_hours': relationship.totalHours,
        'leadership_level': relationship.currentLeadershipLevel,
      });
    }
  }
}

class VolunteerOpportunityRepositoryImpl implements VolunteerOpportunityRepository {
  final DatabaseService _db = DatabaseService.to;

  @override
  Future<VolunteerOpportunity?> getOpportunity(String id) async {
    final result = await _db.crudGet('volunteer_opportunities', queryParams: {'id': id});

    if (result.isEmpty) return null;

    final row = result.first;
    final col = row.toColumnMap();
    final rawDigital = col['is_digital'] ?? row[7];
    return VolunteerOpportunity(
      id: (col['id'] ?? row[0]).toString(),
      organizationId: (col['organization_id'] ?? row[1]).toString(),
      programId: (col['program_id'] ?? row[2])?.toString(),
      title: (col['title'] ?? row[3]).toString(),
      description: (col['description'] ?? row[4]).toString(),
      category: (col['category'] ?? row[5]).toString(),
      requiredSkills: [],
      location: (col['location'] ?? row[6]).toString(),
      isDigital: rawDigital == true || rawDigital?.toString().toLowerCase() == 'true',
      status: (col['status'] ?? row[8]).toString(),
    );
  }

  @override
  Future<List<VolunteerOpportunity>> listOpportunities({String? organizationId, String? category}) async {
    final params = <String, dynamic>{};
    if (organizationId != null) params['organization_id'] = organizationId;
    if (category != null) params['category'] = category;

    final result = await _db.crudGet('volunteer_opportunities', queryParams: params);

    return result.map((row) {
      final col = row.toColumnMap();
      final rawDigital = col['is_digital'] ?? row[7];
      return VolunteerOpportunity(
        id: (col['id'] ?? row[0]).toString(),
        organizationId: (col['organization_id'] ?? row[1]).toString(),
        programId: (col['program_id'] ?? row[2])?.toString(),
        title: (col['title'] ?? row[3]).toString(),
        description: (col['description'] ?? row[4]).toString(),
        category: (col['category'] ?? row[5]).toString(),
        requiredSkills: [],
        location: (col['location'] ?? row[6]).toString(),
        isDigital: rawDigital == true || rawDigital?.toString().toLowerCase() == 'true',
        status: (col['status'] ?? row[8]).toString(),
      );
    }).toList();
  }

  @override
  Future<void> saveOpportunity(VolunteerOpportunity opportunity) async {
    final existing = await _db.crudGet('volunteer_opportunities', queryParams: {'id': opportunity.id});
    if (existing.isNotEmpty) {
      await _db.crudUpdate('volunteer_opportunities', opportunity.id, {
        'title': opportunity.title,
        'description': opportunity.description,
        'category': opportunity.category,
        'location': opportunity.location,
        'is_digital': opportunity.isDigital,
        'status': opportunity.status,
      });
    } else {
      await _db.crudCreate('volunteer_opportunities', {
        'id': opportunity.id,
        'organization_id': opportunity.organizationId,
        'program_id': opportunity.programId,
        'title': opportunity.title,
        'description': opportunity.description,
        'category': opportunity.category,
        'location': opportunity.location,
        'is_digital': opportunity.isDigital,
        'status': opportunity.status,
      });
    }
  }
}

class VolunteerHoursRepositoryImpl implements VolunteerHoursRepository {
  final DatabaseService _db = DatabaseService.to;

  @override
  Future<VolunteerHours?> getHours(String volunteerId) async {
    final result = await _db.crudGet('volunteer_hours', queryParams: {'user_id': volunteerId});

    if (result.isEmpty) return null;

    double total = 0;
    final Map<String, double> byOrg = {};

    for (final row in result) {
      final col = row.toColumnMap();
      final orgId = (col['organization_id'] ?? row[1]).toString();
      final hours = double.tryParse((col['duration_hours'] ?? row[2]).toString()) ?? 0.0;
      byOrg[orgId] = (byOrg[orgId] ?? 0.0) + hours;
      total += hours;
    }

    return VolunteerHours(
      volunteerId: volunteerId,
      totalHours: total,
      hoursByOrganization: byOrg,
    );
  }

  @override
  Future<void> recordSession(VolunteerSession session) async {
    final existing = await _db.crudGet('volunteer_sessions', queryParams: {'id': session.id});
    if (existing.isNotEmpty) {
      await _db.crudUpdate('volunteer_sessions', session.id, {
        'end_time': session.endTime?.toIso8601String(),
        'status': session.status,
      });
    } else {
      await _db.crudCreate('volunteer_sessions', {
        'id': session.id,
        'user_id': session.volunteerId,
        'opportunity_id': session.opportunityId,
        'start_time': session.startTime.toIso8601String(),
        'end_time': session.endTime?.toIso8601String(),
        'status': session.status,
      });
    }
  }

  @override
  Future<void> recordTime(VolunteerTimeRecord record) async {
    final sessionResult = await _db.crudGet('volunteer_sessions', queryParams: {'id': record.sessionId});
    if (sessionResult.isEmpty) return;

    final sCol = sessionResult.first.toColumnMap();
    final userId = (sCol['user_id'] ?? sessionResult.first[0]).toString();
    final oppId = (sCol['opportunity_id'] ?? sessionResult.first[1]).toString();

    final oppResult = await _db.crudGet('volunteer_opportunities', queryParams: {'id': oppId});
    if (oppResult.isEmpty) return;
    final oCol = oppResult.first.toColumnMap();
    final orgId = (oCol['organization_id'] ?? oppResult.first[0]).toString();

    await _db.crudCreate('volunteer_hours', {
      'id': record.id,
      'session_id': record.sessionId,
      'user_id': userId,
      'organization_id': orgId,
      'duration_hours': record.durationInHours,
      'recorded_at': record.recordedAt.toIso8601String(),
    });

    final relResult = await _db.crudGet('volunteer_relationships', queryParams: {
      'user_id': userId,
      'organization_id': orgId,
    });
    if (relResult.isNotEmpty) {
      final relCol = relResult.first.toColumnMap();
      final currentHours = double.tryParse((relCol['total_hours'] ?? relResult.first[4]).toString()) ?? 0.0;
      final relId = relCol['id'] ?? relResult.first[0];
      if (relId != null) {
        await _db.crudUpdate('volunteer_relationships', relId.toString(), {
          'total_hours': currentHours + record.durationInHours,
          'last_active_date': record.recordedAt.toIso8601String(),
        });
      }
    }
  }
}

class VolunteerImpactRepositoryImpl implements VolunteerImpactRepository {
  final DatabaseService _db = DatabaseService.to;

  @override
  Future<VolunteerImpact?> getImpact(String volunteerId) async {
    final impacts = await _db.crudGet('volunteer_impacts', queryParams: {'user_id': volunteerId});
    if (impacts.isEmpty) return null;

    final categories = await _db.crudGet('volunteer_impact_categories');
    final Map<String, String> catMap = {};
    for (final c in categories) {
      final cCol = c.toColumnMap();
      final cId = (cCol['id'] ?? c[0]).toString();
      final cName = (cCol['name'] ?? c[1]).toString();
      if (cId.isNotEmpty) catMap[cId] = cName;
    }

    final Map<String, double> aggregates = {};
    final List<ImpactRecord> records = impacts.map((row) {
      final col = row.toColumnMap();
      final catId = (col['category_id'] ?? row[3]).toString();
      final catName = catMap[catId] ?? 'General';
      final val = double.tryParse((col['impact_value'] ?? row[4]).toString()) ?? 0.0;
      aggregates[catName] = (aggregates[catName] ?? 0.0) + val;

      return ImpactRecord(
        id: (col['id'] ?? row[0]).toString(),
        volunteerId: (col['user_id'] ?? row[1]).toString(),
        organizationId: (col['organization_id'] ?? row[2]).toString(),
        categoryId: catId,
        value: val,
        recordedAt: DateTime.tryParse((col['recorded_at'] ?? row[5]).toString()) ?? DateTime.now(),
        verificationLevel: VerificationLevel.selfReported,
      );
    }).toList();

    return VolunteerImpact(
      volunteerId: volunteerId,
      records: records,
      aggregateImpact: aggregates,
    );
  }

  @override
  Future<void> recordImpact(ImpactRecord record) async {
    await _db.crudCreate('volunteer_impacts', {
      'id': record.id,
      'user_id': record.volunteerId,
      'organization_id': record.organizationId,
      'category_id': record.categoryId,
      'impact_value': record.value,
      'recorded_at': record.recordedAt.toIso8601String(),
    });
  }
}
