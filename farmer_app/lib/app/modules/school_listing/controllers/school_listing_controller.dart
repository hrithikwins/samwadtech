import 'package:get/get.dart';
import '../../../data/repositories/gurukul_repository.dart';

class SchoolListingController extends GetxController {
  final _repository = GurukulRepository();

  final schools = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSchools();
  }

  Future<void> fetchSchools() async {
    isLoading.value = true;
    try {
      schools.value = await _repository.getGurukuls();
    } finally {
      isLoading.value = false;
    }
  }

  void sponsorStudent(String schoolId) {
    Get.snackbar('Sponsorship', 'Thank you for supporting traditional education.');
  }
}
