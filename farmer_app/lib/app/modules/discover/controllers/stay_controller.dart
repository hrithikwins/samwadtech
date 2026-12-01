import 'package:get/get.dart';
import '../../../data/repositories/stay_repository.dart';

class StayController extends GetxController {
  final _repository = StayRepository();

  final stays = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStays();
  }

  Future<void> fetchStays() async {
    isLoading.value = true;
    try {
      stays.value = await _repository.getStays();
    } finally {
      isLoading.value = false;
    }
  }

  void bookStay(String stayId) {
    Get.snackbar('Booking Request', 'Verification request sent to the property manager.');
  }
}
