import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../../../data/repositories/position_repository.dart';

class PositionSystemController extends GetxController {
  final _repository = PositionRepository();

  final nearbyTemples = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isGeofencingEnabled = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNearby();
  }

  Future<void> fetchNearby() async {
    isLoading.value = true;
    try {
      final pos = await Geolocator.getCurrentPosition();
      nearbyTemples.value = await _repository.getNearbyTemples(pos.latitude, pos.longitude);
    } finally {
      isLoading.value = false;
    }
  }

  void toggleGeofencing() {
    isGeofencingEnabled.value = !isGeofencingEnabled.value;
    Get.snackbar('Geofencing', isGeofencingEnabled.value ? 'Sacred alerts enabled.' : 'Alerts paused.');
  }
}
