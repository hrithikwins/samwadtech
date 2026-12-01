import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../data/repositories/organization_follower_repository.dart';
import '../../data/repositories/temple_repository.dart';
import '../../data/services/database_service.dart';
import '../../data/services/sacred_time_service.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/root/controllers/root_controller.dart';
import 'entity_type.dart';

class EntityHubController extends GetxController {
  final OrganizationFollowerRepository _followRepo = OrganizationFollowerRepository();
  final SacredTimeService _sacredTime = SacredTimeService();
  final DatabaseService _db = DatabaseService.to;

  final EntityType entityType;
  final String entityId;

  final institutionData = Rxn<Map<String, dynamic>>();
  final sacredStatus = Rxn<SacredTimeStatus>();
  final schedule = <Map<String, dynamic>>[].obs;
  final isFollowing = false.obs;
  final followerCount = 0.obs;
  final isLoading = true.obs;

  EntityHubController({
    required this.entityType,
    required this.entityId,
  });

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  Future<void> fetchAll() async {
    isLoading.value = true;
    try {
      await Future.wait([
        fetchInstitution(),
        fetchSacredState(),
        fetchSchedule(),
        fetchFollowStatus(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  String _getUserId() {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && user.id.isNotEmpty && user.id != '00000000-0000-0000-0000-000000000000') {
        return user.id;
      }
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
      return '1';
    } catch (_) {
      return '1';
    }
  }

  Future<void> fetchInstitution() async {
    try {
      if (entityType == EntityType.temple) {
        final details = await TempleRepository().getTempleDetails(entityId);
        if (details != null) {
          institutionData.value = {
            'id': entityId,
            'uid': entityId,
            'name': details['name'],
            'description': details['description'],
            'type': 'temple',
            'lat': (details['lat'] as num?)?.toDouble() ?? 0.0,
            'lon': (details['lng'] as num?)?.toDouble() ?? 0.0,
            'imageUrl': details['imageUrl'],
            'materials': details['materials'],
            'structural_notes': details['structural_notes'],
            'lineage': details['lineage'],
            'website': details['website'],
            'phone': details['phone'],
            'email': details['email'],
            'accommodation': details['accommodation'],
            'facilities': details['facilities'],
            'visitor_info': details['visitor_info'],
          };
          return;
        }
      }

      final idInt = int.tryParse(entityId);
      if (idInt != null) {
        final result = await _db.crudGet('institutions', queryParams: {'id': idInt.toString()});
        if (result.isNotEmpty) {
          institutionData.value = result.first.toColumnMap();
        }
      }
    } catch (e) {
      debugPrint('Error fetching institution: $e');
    }
  }

  Future<void> fetchSacredState() async {
    sacredStatus.value = await _sacredTime.getSacredState(entityId);
  }

  /// Override in subclasses to fetch additional org-specific data.
  Future<void> fetchOrganization() async {}

  Map<String, dynamic>? get organizationData => institutionData.value;

  Future<void> fetchSchedule() async {
    if (entityType == EntityType.temple) {
      final rituals = await TempleRepository().getLiveRituals(entityId);
      schedule.value = rituals;
    } else {
      try {
        final now = DateTime.now();
        final dayOfWeek = now.weekday % 7;
        final idInt = int.tryParse(entityId);
        if (idInt != null) {
          final result = await _db.crudGet(
            'institution_schedules',
            queryParams: {'institution_id': idInt.toString(), 'day_of_week': dayOfWeek.toString()},
          );

          schedule.value = result.map((row) => row.toColumnMap()).toList();
        }
      } catch (e) {
        debugPrint('Error fetching schedule: $e');
      }
    }
  }

  Future<void> fetchFollowStatus() async {
    try {
      final userId = _getUserId();
      isFollowing.value = await _followRepo.isFollowing(userId, entityId, entityType.name);
      followerCount.value = await _followRepo.getFollowerCount(entityId, entityType.name);
    } catch (_) {}
  }

  Future<void> toggleFollow() async {
    final userId = _getUserId();
    if (isFollowing.value) {
      await _followRepo.unfollowOrganization(userId, entityId, entityType.name);
      isFollowing.value = false;
      followerCount.value--;
    } else {
      await _followRepo.followOrganization(userId, entityId, entityType.name);
      isFollowing.value = true;
      followerCount.value++;
    }
    // Refresh sangha data to reflect the change
    try {
      Get.find<RootController>().switchToSangha();
    } catch (_) {}
  }

  void navigateToChat() {
    try {
      Get.find<RootController>().switchToSangha();
    } catch (_) {
      Get.toNamed('/root');
    }
  }
}
