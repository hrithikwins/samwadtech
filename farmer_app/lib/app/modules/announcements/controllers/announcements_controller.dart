import 'package:get/get.dart';
import '../../../data/repositories/broadcaster_repository.dart';

class AnnouncementsController extends GetxController {
  final _repository = BroadcasterRepository();

  final announcements = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAnnouncements();
  }

  Future<void> fetchAnnouncements() async {
    isLoading.value = true;
    try {
      announcements.value = await _repository.getBroadcastFeed();
    } finally {
      isLoading.value = false;
    }
  }
}
