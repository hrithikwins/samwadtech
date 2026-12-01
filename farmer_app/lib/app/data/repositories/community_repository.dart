import 'package:dharma_kendra/domain/community/entities/community.dart';
import 'package:dharma_kendra/domain/community/entities/community_member.dart';
import 'package:dharma_kendra/domain/community/entities/community_membership.dart';
import 'package:dharma_kendra/domain/community/entities/community_metrics.dart';
import 'package:dharma_kendra/domain/community/entities/community_recognition.dart';
import 'package:dharma_kendra/domain/community/entities/community_role.dart';
import 'package:dharma_kendra/domain/community/entities/community_type.dart';
import 'package:dharma_kendra/domain/community/entities/community_milestone.dart';
import 'package:dharma_kendra/domain/community/entities/membership_status.dart';
import 'package:dharma_kendra/domain/community/interfaces/community_repository.dart';
import '../services/database_service.dart';

class CommunityRepository implements
    ICommunityRepository,
    ICommunityMembershipRepository,
    ICommunityRoleRepository,
    ICommunityRecognitionRepository,
    ICommunityMetricsRepository {

  final DatabaseService _db = DatabaseService.to;

  // ICommunityRepository Implementation

  @override
  Future<Community?> getById(String id) async {
    try {
      final result = await _db.crudGet('communities', queryParams: {'id': id});
      if (result.isEmpty) return null;

      final row = result.first;
      final col = row.toColumnMap();
      final metadata = col['metadata'] as Map<String, dynamic>? ?? (row[6] as Map<String, dynamic>? ?? {});
      return Community(
        id: (col['id'] ?? row[0]).toString(),
        name: (col['name'] ?? row[1]).toString(),
        description: (col['description'] ?? row[2]).toString(),
        type: _parseCommunityType((col['type'] ?? row[3]).toString()),
        organizationId: (col['organization_id'] ?? row[4])?.toString(),
        parentCommunityId: (col['parent_community_id'] ?? row[5])?.toString(),
        metadata: metadata,
        createdAt: DateTime.tryParse((col['created_at'] ?? row[7]).toString()) ?? DateTime.now(),
        purpose: metadata['purpose']?.toString() ?? '',
        tradition: metadata['tradition']?.toString(),
        focusAreas: (metadata['focus_areas'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        values: (metadata['values'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Community>> getAll() async {
    try {
      final result = await _db.crudGet('communities');
      return result.map((row) {
        final col = row.toColumnMap();
        final metadata = col['metadata'] as Map<String, dynamic>? ?? (row[6] as Map<String, dynamic>? ?? {});
        return Community(
          id: (col['id'] ?? row[0]).toString(),
          name: (col['name'] ?? row[1]).toString(),
          description: (col['description'] ?? row[2]).toString(),
          type: _parseCommunityType((col['type'] ?? row[3]).toString()),
          organizationId: (col['organization_id'] ?? row[4])?.toString(),
          parentCommunityId: (col['parent_community_id'] ?? row[5])?.toString(),
          metadata: metadata,
          createdAt: DateTime.tryParse((col['created_at'] ?? row[7]).toString()) ?? DateTime.now(),
          purpose: metadata['purpose']?.toString() ?? '',
          tradition: metadata['tradition']?.toString(),
          focusAreas: (metadata['focus_areas'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
          values: (metadata['values'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> save(Community community) async {
    final meta = Map<String, dynamic>.from(community.metadata);
    meta['purpose'] = community.purpose;
    meta['tradition'] = community.tradition;
    meta['focus_areas'] = community.focusAreas;
    meta['values'] = community.values;

    final existing = await _db.crudGet('communities', queryParams: {'id': community.id});
    if (existing.isNotEmpty) {
      await _db.crudUpdate('communities', community.id, {
        'name': community.name,
        'description': community.description,
        'type': community.type.name,
        'organization_id': community.organizationId,
        'parent_community_id': community.parentCommunityId,
        'metadata': meta,
      });
    } else {
      await _db.crudCreate('communities', {
        'id': community.id,
        'name': community.name,
        'description': community.description,
        'type': community.type.name,
        'organization_id': community.organizationId,
        'parent_community_id': community.parentCommunityId,
        'metadata': meta,
        'created_at': community.createdAt.toIso8601String(),
      });
    }
  }

  // Milestone support
  Future<List<CommunityMilestone>> getCommunityMilestones(String communityId) async {
    try {
      final result = await _db.crudGet(
        'community_milestones',
        queryParams: {'community_id': communityId},
      );
      return result.map((row) {
        final col = row.toColumnMap();
        return CommunityMilestone(
          id: (col['id'] ?? row[0]).toString(),
          communityId: (col['community_id'] ?? row[1]).toString(),
          title: (col['title'] ?? row[2]).toString(),
          description: (col['description'] ?? row[3]).toString(),
          targetValue: ((col['target_value'] ?? row[4]) as num?)?.toDouble() ?? 0.0,
          metricType: (col['metric_type'] ?? row[5]).toString(),
          isReached: (col['is_reached'] ?? row[6]) as bool? ?? false,
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Leadership History Support
  Future<List<RoleHistory>> getRoleHistory(String userId, String communityId) async {
    return [];
  }

  Future<List<Map<String, dynamic>>> getCommunityHighlights(String communityId) async {
    return [];
  }

  // ICommunityMembershipRepository Implementation

  @override
  Future<CommunityMembership?> getMembership(String userId, String communityId) async {
    try {
      final result = await _db.crudGet(
        'community_memberships',
        queryParams: {'user_id': userId, 'community_id': communityId},
      );
      if (result.isEmpty) return null;

      final row = result.first;
      final col = row.toColumnMap();
      return CommunityMembership(
        id: (col['id'] ?? row[0]).toString(),
        userId: (col['user_id'] ?? row[1]).toString(),
        communityId: (col['community_id'] ?? row[2]).toString(),
        status: _parseMembershipStatus((col['status'] ?? row[3]).toString()),
        updatedAt: DateTime.tryParse((col['updated_at'] ?? row[4]).toString()) ?? DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<CommunityMember>> getMembers(String communityId) async {
    try {
      final result = await _db.crudGet(
        'community_roles',
        queryParams: {'community_id': communityId, 'is_active': 'true'},
      );
      return result.map((row) {
        final col = row.toColumnMap();
        return CommunityMember(
          userId: (col['user_id'] ?? row[0]).toString(),
          communityId: (col['community_id'] ?? row[1]).toString(),
          role: _parseCommunityRole((col['role'] ?? row[2]).toString()),
          joinedAt: DateTime.tryParse((col['joined_at'] ?? row[3]).toString()) ?? DateTime.now(),
          isActive: (col['is_active'] ?? row[4]) as bool? ?? true,
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> addMember(CommunityMember member) async {
    final existing = await _db.crudGet('community_roles', queryParams: {
      'user_id': member.userId,
      'community_id': member.communityId,
    });
    if (existing.isNotEmpty) {
      final id = existing.first.toColumnMap()['id'] ?? existing.first[0];
      if (id != null) {
        await _db.crudUpdate('community_roles', id.toString(), {
          'role': member.role.name,
          'is_active': member.isActive,
        });
      }
    } else {
      await _db.crudCreate('community_roles', {
        'user_id': member.userId,
        'community_id': member.communityId,
        'role': member.role.name,
        'joined_at': member.joinedAt.toIso8601String(),
        'is_active': member.isActive,
      });
    }
  }

  @override
  Future<void> removeMember(String userId, String communityId) async {
    final existing = await _db.crudGet('community_roles', queryParams: {
      'user_id': userId,
      'community_id': communityId,
    });
    for (final row in existing) {
      final id = row.toColumnMap()['id'] ?? row[0];
      if (id != null) {
        await _db.crudUpdate('community_roles', id.toString(), {'is_active': false});
      }
    }
  }

  // ICommunityRoleRepository Implementation

  @override
  Future<void> updateRole(String userId, String communityId, CommunityRole role) async {
    final existing = await _db.crudGet('community_roles', queryParams: {
      'user_id': userId,
      'community_id': communityId,
    });
    for (final row in existing) {
      final id = row.toColumnMap()['id'] ?? row[0];
      if (id != null) {
        await _db.crudUpdate('community_roles', id.toString(), {'role': role.name});
      }
    }
  }

  // ICommunityRecognitionRepository Implementation

  @override
  Future<void> addRecognition(CommunityRecognition recognition) async {
    await _db.crudCreate('community_recognitions', {
      'id': recognition.id,
      'user_id': recognition.userId,
      'community_id': recognition.communityId,
      'title': recognition.title,
      'reason': recognition.reason,
      'type': recognition.type,
      'awarded_at': recognition.awardedAt.toIso8601String(),
    });
  }

  @override
  Future<List<CommunityRecognition>> getByUserId(String userId) async {
    try {
      final result = await _db.crudGet(
        'community_recognitions',
        queryParams: {'user_id': userId},
      );
      return result.map((row) {
        final col = row.toColumnMap();
        return CommunityRecognition(
          id: (col['id'] ?? row[0]).toString(),
          userId: (col['user_id'] ?? row[1]).toString(),
          communityId: (col['community_id'] ?? row[2]).toString(),
          title: (col['title'] ?? row[3]).toString(),
          reason: (col['reason'] ?? row[4]).toString(),
          type: (col['type'] ?? row[5]).toString(),
          awardedAt: DateTime.tryParse((col['awarded_at'] ?? row[6]).toString()) ?? DateTime.now(),
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // ICommunityMetricsRepository Implementation

  @override
  Future<CommunityMetrics> getMetrics(String communityId) async {
    try {
      final count = await _db.crudCount(
        'community_roles',
        queryParams: {'community_id': communityId, 'is_active': 'true'},
      );

      return CommunityMetrics(
        communityId: communityId,
        memberCount: count,
        activeEvents: 0,
        volunteerHours: 0.0,
        learningHours: 0,
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      return CommunityMetrics(
        communityId: communityId,
        memberCount: 0,
        activeEvents: 0,
        volunteerHours: 0.0,
        learningHours: 0,
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> updateMetrics(CommunityMetrics metrics) async {}

  // Helper Parsers

  CommunityType _parseCommunityType(String type) {
    return CommunityType.values.firstWhere(
      (e) => e.name == type,
      orElse: () => CommunityType.custom,
    );
  }

  MembershipStatus _parseMembershipStatus(String status) {
    return MembershipStatus.values.firstWhere(
      (e) => e.name == status,
      orElse: () => MembershipStatus.inactive,
    );
  }

  CommunityRole _parseCommunityRole(String role) {
    return CommunityRole.values.firstWhere(
      (e) => e.name == role,
      orElse: () => CommunityRole.member,
    );
  }

  // Backward compatibility methods
  Future<List<String>> getYatraCircles() async {
    final communities = await getAll();
    return communities
        .where((c) => c.type == CommunityType.pilgrimage)
        .map((c) => c.name)
        .toList();
  }
}
