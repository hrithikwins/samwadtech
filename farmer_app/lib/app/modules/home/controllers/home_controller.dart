import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../routes/app_pages.dart';
import '../../../data/services/home_journey_aggregate_service.dart';
import '../../../data/models/home/home_journey_aggregate.dart';

class HomeController extends GetxController {
  final HomeJourneyAggregateService _aggregateService = Get.find<HomeJourneyAggregateService>();

  final aggregate = Rxn<HomeJourneyAggregate>();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchHomeData();
  }

  String _getUserId() {
    try {
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
    } catch (_) {}
    return '1';
  }

  Future<void> fetchHomeData() async {
    isLoading.value = true;
    try {
      aggregate.value = await _aggregateService.getHomeData(_getUserId());
    } catch (e) {
      Get.snackbar('Error', 'Failed to load your Dharma Journey');
    } finally {
      isLoading.value = false;
    }
  }

  void onActivityCenterTap() {
    Get.toNamed(Routes.ACTIVITY_CENTER);
  }
}
