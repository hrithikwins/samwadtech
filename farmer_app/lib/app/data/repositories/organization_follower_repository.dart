import '../services/api_service.dart';

abstract class IOrganizationFollowerRepository {
  Future<bool> followOrganization(String userId, String orgId, String orgType);
  Future<bool> unfollowOrganization(String userId, String orgId, String orgType);
  Future<bool> isFollowing(String userId, String orgId, String orgType);
  Future<List<Map<String, dynamic>>> getFollowedEntities(String userId);
  Future<int> getFollowerCount(String orgId, String orgType);
}

class OrganizationFollowerRepository implements IOrganizationFollowerRepository {
  @override
  Future<bool> followOrganization(String userId, String orgId, String orgType) async {
    try {
      await ApiService.to.followEntity(userId, orgType, orgId);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> unfollowOrganization(String userId, String orgId, String orgType) async {
    try {
      await ApiService.to.unfollowEntity(userId, orgType, orgId);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> isFollowing(String userId, String orgId, String orgType) async {
    try {
      return await ApiService.to.isFollowing(userId, orgType, orgId);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getFollowedEntities(String userId) async {
    try {
      return await ApiService.to.getFollowedEntities(userId);
    } catch (_) {
      return [];
    }
  }

  @override
  Future<int> getFollowerCount(String orgId, String orgType) async {
    try {
      return await ApiService.to.getFollowerCount(orgType, orgId);
    } catch (_) {
      return 0;
    }
  }
}
