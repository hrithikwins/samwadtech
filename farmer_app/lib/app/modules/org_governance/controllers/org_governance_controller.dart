import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../data/repositories/organization_repository.dart';
import '../../../data/services/database_service.dart';
import '../../auth/controllers/auth_controller.dart';

class OrgGovernanceController extends GetxController {
  final _repository = OrganizationRepository();
  final _db = DatabaseService.to;

  final orgDetails = Rxn<Map<String, dynamic>>();
  final members = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrgData();
  }

  String _getOrgId() {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && user.organizations.isNotEmpty) {
        return user.organizations.first;
      }
    } catch (_) {}
    return '';
  }

  Future<void> fetchOrgData() async {
    isLoading.value = true;
    try {
      String orgId = _getOrgId();
      if (orgId.isEmpty) {
        final userId = _getUserId();
        final result = await _db.crudGet('user_organization_memberships', queryParams: {
          'user_id': int.tryParse(userId) ?? 1,
          'role': 'ADMIN',
        }, limit: 1);
        if (result.isNotEmpty) {
          orgId = result.first.toColumnMap()['organization_id']?.toString() ?? '';
        }
      }
      if (orgId.isEmpty) orgId = 'kashi-vishwanath';
      orgDetails.value = await _repository.getOrgDetails(orgId);
      members.value = await _repository.getOrgMembers(orgId);
    } catch (e) {
      debugPrint('Org governance fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String _getUserId() {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && user.id.isNotEmpty) return user.id;
    } catch (_) {}
    return '1';
  }
}
