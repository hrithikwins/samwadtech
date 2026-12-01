import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/farmer_api_service.dart';

class FarmerHomeController extends GetxController {
  final FarmerApiService api = Get.put(FarmerApiService());

  final activeRole = 'farmer'.obs;
  final isLoading = true.obs;
  final dashboardData = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  void switchRole(String role) {
    if (activeRole.value == role) return;
    activeRole.value = role;
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    isLoading.value = true;
    try {
      final res = await api.getDashboard(activeRole.value);
      dashboardData.value = res;
    } catch (e) {
      debugPrint('Error fetching dashboard: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
