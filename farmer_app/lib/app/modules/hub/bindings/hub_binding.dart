import 'package:get/get.dart';
import '../controllers/hub_controller.dart';
import '../controllers/media_controller.dart';
import '../services/hub_service.dart';

class HubBinding extends Bindings {
  @override
  void dependencies() {
    // HubService must be singleton since it's accessed via HubService.to
    Get.put(HubService());
    Get.lazyPut<MediaController>(() => MediaController());
    Get.lazyPut<HubController>(() => HubController());
  }
}
