import 'package:get/get.dart';
import '../../../core/entity_hub/entity_hub_controller.dart';
import '../controllers/event_hub_controller.dart';

class EventHubBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EventHubController>(
      () => EventHubController(eventId: Get.parameters['id'] ?? Get.arguments?['id']?.toString() ?? Get.arguments?['uid']?.toString() ?? ''),
    );
    Get.lazyPut<EntityHubController>(
      () => Get.find<EventHubController>(),
    );
  }
}
