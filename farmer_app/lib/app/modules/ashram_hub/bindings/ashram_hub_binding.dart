import 'package:get/get.dart';
import '../../../core/entity_hub/entity_hub_controller.dart';
import '../controllers/ashram_hub_controller.dart';

class AshramHubBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AshramHubController>(
      () => AshramHubController(ashramId: Get.parameters['id'] ?? Get.arguments?['id']?.toString() ?? Get.arguments?['uid']?.toString() ?? ''),
    );
    Get.lazyPut<EntityHubController>(
      () => Get.find<AshramHubController>(),
    );
  }
}
