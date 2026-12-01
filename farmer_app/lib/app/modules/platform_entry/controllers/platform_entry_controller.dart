import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:geolocator/geolocator.dart';
import '../../../routes/app_pages.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/values/localization_controller.dart';

class PlatformEntryController extends GetxController {
  final statusText = 'Aligning with your spiritual journey...'.obs;

  @override
  void onInit() {
    super.onInit();
    _handleRouting();
  }

  Future<void> _handleRouting() async {
    // Show splash screen/loading transition briefly
    statusText.value = 'Connecting to Dharma Graph...';
    await Future.delayed(const Duration(milliseconds: 1000));

    final storage = GetStorage();
    final auth = Get.find<AuthController>();

    // 1. Language Sync
    final selectedLang = storage.read<String>('selected_language');
    if (selectedLang != null) {
      Get.find<LocalizationController>().updateLanguage(selectedLang);
    }

    // 2. Location Setup check
    statusText.value = 'Synchronizing sacred geography...';
    try {
      final hasLocPermission = storage.read<bool>('location_granted') ?? false;
      if (hasLocPermission) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
          // Trigger a silent background position fetch to warm up map
          Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
          ).catchError((_) => null);
        }
      }
    } catch (e) {
      debugPrint('Silent location fetch error: $e');
    }

    statusText.value = 'Entering Living Map...';
    await Future.delayed(const Duration(milliseconds: 500));

    // Route directly to root (Discover Tab)
    Get.offAllNamed(Routes.ROOT);
  }
}
