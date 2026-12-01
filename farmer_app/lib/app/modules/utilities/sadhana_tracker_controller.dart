import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../auth/controllers/auth_controller.dart';
import '../../data/repositories/sadhana_repository.dart';

class SadhanaTrackerController extends GetxController {
  final _repository = SadhanaRepository();

  final logs = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  String get _userId {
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

  @override
  void onInit() {
    super.onInit();
    fetchLogs();
  }

  Future<void> fetchLogs() async {
    isLoading.value = true;
    try {
      logs.value = await _repository.getSadhanaLogs(_userId);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addLog(String type, String name, int count) async {
    await _repository.logSadhana(_userId, type, name, count);
    await fetchLogs();
    Get.snackbar('Sadhana Recorded', 'Your $name session has been logged.');
  }
}
