import 'package:get/get.dart';
import '../../../data/repositories/community_repository.dart';

class CommunityController extends GetxController {
  final _repository = CommunityRepository();
  final yatraCircles = <String>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCircles();
  }

  Future<void> fetchCircles() async {
    isLoading.value = true;
    try {
      yatraCircles.value = await _repository.getYatraCircles();
    } catch (e) {
      yatraCircles.value = [
        'Varanasi Seekers',
        'Rameswaram Pilgrims',
        'Himalayan Seva',
      ];
    } finally {
      isLoading.value = false;
    }
  }

  void joinCircle(String circle) {
    Get.snackbar('Circle Joined', 'You are now part of $circle');
  }
}
