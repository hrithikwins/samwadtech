import 'package:get/get.dart';
import '../../../data/repositories/satsang_repository.dart';

class SatsangController extends GetxController {
  final _repository = SatsangRepository();

  final satsangs = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSatsangs();
  }

  Future<void> fetchSatsangs() async {
    isLoading.value = true;
    try {
      satsangs.value = await _repository.getSatsangs();
    } finally {
      isLoading.value = false;
    }
  }

  void joinSatsang(String id) {
    Get.snackbar('Joining Satsang', 'Connecting you to the sacred discourse...');
  }
}
