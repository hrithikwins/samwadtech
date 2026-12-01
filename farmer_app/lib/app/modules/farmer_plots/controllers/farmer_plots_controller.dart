import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/farmer_api_service.dart';

class FarmerPlotsController extends GetxController {
  final FarmerApiService api = Get.put(FarmerApiService());

  final isLoading = true.obs;
  final assets = <Map<String, dynamic>>[].obs;
  final timeline = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchPlots();
  }

  Future<void> fetchPlots() async {
    isLoading.value = true;
    try {
      final res = await api.getPlots('farmer');
      final assetList = (res['assets'] as List<dynamic>?) ?? [];
      final timeList = (res['timeline'] as List<dynamic>?) ?? [];

      assets.assignAll(assetList.map((e) => e as Map<String, dynamic>).toList());
      timeline.assignAll(timeList.map((e) => e as Map<String, dynamic>).toList());
    } catch (e) {
      debugPrint('Error fetching plots: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
