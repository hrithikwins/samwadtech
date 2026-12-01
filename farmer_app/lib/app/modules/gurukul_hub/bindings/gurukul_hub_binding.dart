import 'package:get/get.dart';
import '../../../core/entity_hub/entity_hub_controller.dart';
import '../controllers/gurukul_hub_controller.dart';

class GurukulHubBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GurukulHubController>(
      () => GurukulHubController(gurukulId: Get.parameters['id'] ?? Get.arguments?['id']?.toString() ?? Get.arguments?['uid']?.toString() ?? ''),
    );
    Get.lazyPut<EntityHubController>(
      () => Get.find<GurukulHubController>(),
    );
  }
}
