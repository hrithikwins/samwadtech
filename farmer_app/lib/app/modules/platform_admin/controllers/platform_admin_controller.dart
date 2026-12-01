import 'package:get/get.dart';
import '../../../data/repositories/review_repository.dart';

class PlatformAdminController extends GetxController {
  final _repository = ReviewRepository();

  final reviews = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReviews();
  }

  Future<void> fetchReviews() async {
    isLoading.value = true;
    try {
      reviews.value = await _repository.getPendingReviews();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> vote(String id, bool up) async {
    await _repository.voteReview(id, up ? 'UP' : 'DOWN');
    Get.snackbar('Vote Recorded', 'Your contribution to sacred accuracy is valued.');
    await fetchReviews();
  }
}
