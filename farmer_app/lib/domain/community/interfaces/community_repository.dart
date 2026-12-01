import 'package:dharma_kendra/domain/community/entities/community.dart';
import 'package:dharma_kendra/domain/community/entities/community_member.dart';
import 'package:dharma_kendra/domain/community/entities/community_membership.dart';
import 'package:dharma_kendra/domain/community/entities/community_recognition.dart';
import 'package:dharma_kendra/domain/community/entities/community_metrics.dart';
import 'package:dharma_kendra/domain/community/entities/community_role.dart';

abstract class ICommunityRepository {
  Future<Community?> getById(String id);
  Future<List<Community>> getAll();
  Future<void> save(Community community);
}

abstract class ICommunityMembershipRepository {
  Future<CommunityMembership?> getMembership(String userId, String communityId);
  Future<List<CommunityMember>> getMembers(String communityId);
  Future<void> addMember(CommunityMember member);
  Future<void> removeMember(String userId, String communityId);
}

abstract class ICommunityRoleRepository {
  Future<void> updateRole(String userId, String communityId, CommunityRole role);
}

abstract class ICommunityRecognitionRepository {
  Future<void> addRecognition(CommunityRecognition recognition);
  Future<List<CommunityRecognition>> getByUserId(String userId);
}

abstract class ICommunityMetricsRepository {
  Future<CommunityMetrics> getMetrics(String communityId);
  Future<void> updateMetrics(CommunityMetrics metrics);
}
