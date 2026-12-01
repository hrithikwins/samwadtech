import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../data/services/database_service.dart';
import '../../auth/controllers/auth_controller.dart';
import 'package:dharma_kendra/app/core/entity_hub/entity_hub_controller.dart';
import 'package:dharma_kendra/app/core/entity_hub/entity_type.dart';
import 'package:dharma_kendra/app/data/services/community_aggregate_service.dart';
import 'package:dharma_kendra/domain/community/entities/community.dart';

class StudyCircleHubController extends EntityHubController {
  final CommunityAggregateService _communityService = CommunityAggregateService.to;

  final community = Rxn<Community>();
  final isMember = false.obs;
  final memberCount = 0.obs;

  StudyCircleHubController({required String circleId})
      : super(entityType: EntityType.studyCircle, entityId: circleId);

  @override
  Future<void> fetchAll() async {
    isLoading.value = true;
    try {
      await Future.wait([
        fetchCommunity(),
        fetchOrganization(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCommunity() async {
    try {
      final aggregate = await _communityService.getCommunityAggregate(entityId);
      if (aggregate != null) {
        community.value = aggregate.community;
      }
    } catch (e) {
      community.value = null;
    }
  }

  Future<void> joinCircle() async {
    isLoading.value = true;
    try {
      final userId = _getUserId();
      await DatabaseService.to.crudCreate('community_members', {
        'user_id': int.tryParse(userId) ?? userId,
        'community_id': entityId,
        'role': 'member',
      });
      isMember.value = true;
      memberCount.value += 1;
      Get.snackbar('Success', 'You have joined the study circle');
    } catch (e) {
      Get.snackbar('Error', 'Failed to join: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String _getUserId() {
    try {
      if (Get.isRegistered<AuthController>()) {
        final uid = Get.find<AuthController>().currentUserId;
        if (uid.isNotEmpty) return uid;
      }
      return GetStorage().read('user_id')?.toString() ?? '1';
    } catch (_) {
      return '1';
    }
  }
}
