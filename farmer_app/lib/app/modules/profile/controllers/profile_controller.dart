import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Locale;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../data/models/user_model.dart';
import '../../../data/services/database_service.dart';
import '../../../data/services/secure_config.dart';
import '../../auth/controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final DatabaseService _db = DatabaseService.to;

  final reputationXp = 0.obs;
  final badges = <String>[].obs;
  final isLoading = false.obs;

  UserModel? get user => Get.find<AuthController>().currentUser.value;
  String get userName => user?.name ?? 'Universal Seeker';
  String get userRole => user?.role ?? 'SEEKER';

  @override
  void onInit() {
    super.onInit();
    if (user != null) {
      reputationXp.value = user!.reputationXp;
    }
    fetchBadges();
  }

  Future<void> fetchBadges() async {
    try {
      final userId = Get.find<AuthController>().currentUserId;
      final userIdInt = int.tryParse(userId) ?? 0;
      final res = await _db.crudGet('user_badges', queryParams: {'user_id': userIdInt});
      badges.value = res.map((r) => r.toColumnMap()['badge_name']?.toString() ?? '').where((n) => n.isNotEmpty).toList();
    } catch (e) {
      debugPrint('Badges fetch error: $e');
    }
  }

  Future<void> switchRole(String role) async {
    final auth = Get.find<AuthController>();
    await auth.updateRole(role);
  }

  void toggleLanguage() {
    if (Get.locale?.languageCode == 'hi') {
      Get.updateLocale(const Locale('en', 'US'));
    } else {
      Get.updateLocale(const Locale('hi', 'IN'));
    }
  }

  void logout() {
    Get.find<AuthController>().logout();
  }

  Future<void> deleteAccount() async {
    try {
      final auth = Get.find<AuthController>();
      final userId = auth.currentUserId;
      final uri = Uri.parse('${SecureConfig.apiBaseUrl}/api/v1/account/delete');
      await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'reason': 'User requested self-deletion from mobile app',
        }),
      );
    } catch (e) {
      debugPrint('Error deleting account: $e');
    }
    Get.find<AuthController>().logout();
  }
}
