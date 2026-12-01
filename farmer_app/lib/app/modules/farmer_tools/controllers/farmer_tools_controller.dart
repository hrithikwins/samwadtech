import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/farmer_api_service.dart';

class FarmerToolsController extends GetxController {
  final FarmerApiService api = Get.put(FarmerApiService());

  // Current tab inside Tools Hub: 0 = Management, 1 = Monitoring, 2 = Synthesis
  final selectedToolIndex = 0.obs;

  // Farm Management State
  final isManagementLoading = false.obs;
  final plotData = <String, dynamic>{}.obs;
  final activities = <Map<String, dynamic>>[].obs;
  final financials = <String, dynamic>{}.obs;
  final expenses = <Map<String, dynamic>>[].obs;
  final soilHealth = <String, dynamic>{}.obs;

  // Crop Monitoring State
  final isMonitoringLoading = false.obs;
  final selectedCrop = 'wheat'.obs;
  final selectedSymptoms = <String>[].obs;
  final monitoringTelemetry = <String, dynamic>{}.obs;
  final diagnoses = <Map<String, dynamic>>[].obs;

  // Crop Synthesis State
  final isSynthesisLoading = false.obs;
  final synthesisCrop = 'wheat'.obs;
  final targetYield = 20.0.obs;
  final plotAcres = 3.8.obs;
  final soilStatus = 'medium'.obs;
  final synthesisResult = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadFarmManagement();
    loadCropMonitoring();
    runSynthesis();
  }

  // --------------------------------------------------------------------------
  // Farm Management Actions
  // --------------------------------------------------------------------------
  Future<void> loadFarmManagement() async {
    isManagementLoading.value = true;
    try {
      final res = await api.getFarmManagement();
      plotData.value = (res['plot'] as Map<String, dynamic>?) ?? {};
      final actList = (res['activities'] as List<dynamic>?) ?? [];
      activities.assignAll(actList.map((e) => e as Map<String, dynamic>).toList());
      financials.value = (res['financials'] as Map<String, dynamic>?) ?? {};
      final expList = (res['expenses'] as List<dynamic>?) ?? [];
      expenses.assignAll(expList.map((e) => e as Map<String, dynamic>).toList());
      soilHealth.value = (res['soilHealth'] as Map<String, dynamic>?) ?? {};
    } catch (e) {
      debugPrint('Error loading farm management: $e');
    } finally {
      isManagementLoading.value = false;
    }
  }

  Future<void> addActivity({
    required String title,
    required String activityType,
    required double costInr,
    required String notes,
  }) async {
    final payload = {
      'title': title,
      'activityType': activityType,
      'costInr': costInr,
      'notes': notes,
      'date': DateTime.now().toIso8601String().split('T')[0],
      'status': 'completed',
    };

    // Optimistic UI update
    activities.insert(0, {
      ...payload,
      'id': 'act-${DateTime.now().millisecondsSinceEpoch}',
      'plotName': 'खसरा 142/2',
    });

    await api.logFarmActivity(payload);
    Get.snackbar(
      'सफलता',
      'गतिविधि सफलतापूर्वक दर्ज की गई!',
      backgroundColor: const Color(0xFF1F4E5B),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  // --------------------------------------------------------------------------
  // Crop Monitoring Actions
  // --------------------------------------------------------------------------
  Future<void> loadCropMonitoring() async {
    isMonitoringLoading.value = true;
    try {
      final res = await api.getCropMonitoring(
        crop: selectedCrop.value,
        symptoms: selectedSymptoms,
      );
      monitoringTelemetry.value = (res['telemetry'] as Map<String, dynamic>?) ?? {};
      final diagList = (res['diagnoses'] as List<dynamic>?) ?? [];
      diagnoses.assignAll(diagList.map((e) => e as Map<String, dynamic>).toList());
    } catch (e) {
      debugPrint('Error loading crop monitoring: $e');
    } finally {
      isMonitoringLoading.value = false;
    }
  }

  void toggleSymptom(String symptomId) {
    if (selectedSymptoms.contains(symptomId)) {
      selectedSymptoms.remove(symptomId);
    } else {
      selectedSymptoms.add(symptomId);
    }
    loadCropMonitoring();
  }

  // --------------------------------------------------------------------------
  // Crop Synthesis Actions
  // --------------------------------------------------------------------------
  Future<void> runSynthesis() async {
    isSynthesisLoading.value = true;
    try {
      final res = await api.calculateCropSynthesis(
        crop: synthesisCrop.value,
        targetYield: targetYield.value,
        acres: plotAcres.value,
        soilStatus: soilStatus.value,
      );
      synthesisResult.value = res;
    } catch (e) {
      debugPrint('Error running synthesis: $e');
    } finally {
      isSynthesisLoading.value = false;
    }
  }

  void setSynthesisCrop(String crop) {
    synthesisCrop.value = crop;
    runSynthesis();
  }

  void setSoilStatus(String status) {
    soilStatus.value = status;
    runSynthesis();
  }

  void updateTargetYield(double yieldVal) {
    targetYield.value = yieldVal;
    runSynthesis();
  }
}
