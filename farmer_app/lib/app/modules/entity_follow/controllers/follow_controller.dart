import 'package:get/get.dart';
import '../../../data/repositories/organization_follower_repository.dart';

import '../../sangha/controllers/sangha_controller.dart';

class FollowController extends GetxController {
  final OrganizationFollowerRepository _followRepo = OrganizationFollowerRepository();

  final followedEntities = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  Future<void> fetchFollowedEntities(String userId) async {
    isLoading.value = true;
    try {
      followedEntities.value = await _followRepo.getFollowedEntities(userId);
    } catch (e) {
      followedEntities.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> follow(String userId, String orgId, {String entityType = 'organization'}) async {
    final result = await _followRepo.followOrganization(userId, orgId, entityType);
    if (result) {
      fetchFollowedEntities(userId);
      try {
        if (Get.isRegistered<SanghaController>()) {
          Get.find<SanghaController>().fetchFollowedEntities(force: true);
        }
      } catch (_) {}
    }
    return result;
  }

  Future<bool> unfollow(String userId, String orgId, {String entityType = 'organization'}) async {
    final result = await _followRepo.unfollowOrganization(userId, orgId, entityType);
    if (result) {
      followedEntities.removeWhere((e) => e['entity_id']?.toString() == orgId);
      try {
        if (Get.isRegistered<SanghaController>()) {
          Get.find<SanghaController>().fetchFollowedEntities(force: true);
        }
      } catch (_) {}
    }
    return result;
  }

  Future<bool> isFollowing(String userId, String orgId, {String entityType = 'organization'}) async {
    return await _followRepo.isFollowing(userId, orgId, entityType);
  }

  Future<int> getFollowerCount(String orgId, {String entityType = 'organization'}) async {
    return await _followRepo.getFollowerCount(orgId, entityType);
  }
}
