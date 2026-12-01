import 'package:get/get.dart';
import '../../../data/repositories/travel_repository.dart';

class TravelController extends GetxController {
  final _repository = TravelRepository();

  final yatras = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchYatras();
  }

  Future<void> fetchYatras() async {
    isLoading.value = true;
    try {
      yatras.value = await _repository.getYatras();
    } finally {
      isLoading.value = false;
    }
  }

  void bookYatra(String yatraId) {
    Get.snackbar('Booking Initiated', 'Your yatra registration is being processed.');
  }
}
