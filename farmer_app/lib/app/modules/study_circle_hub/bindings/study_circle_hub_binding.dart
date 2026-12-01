import 'package:get/get.dart';
import '../../../core/entity_hub/entity_hub_controller.dart';
import '../controllers/study_circle_hub_controller.dart';

class StudyCircleHubBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StudyCircleHubController>(
      () => StudyCircleHubController(circleId: Get.parameters['id'] ?? Get.arguments?['id']?.toString() ?? Get.arguments?['uid']?.toString() ?? ''),
    );
    Get.lazyPut<EntityHubController>(
      () => Get.find<StudyCircleHubController>(),
    );
  }
}
