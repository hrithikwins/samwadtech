import 'package:get/get.dart';
import '../../../core/entity_hub/entity_hub_controller.dart';
import '../controllers/teacher_hub_controller.dart';

class TeacherHubBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TeacherHubController>(
      () => TeacherHubController(teacherId: Get.parameters['id'] ?? Get.arguments?['id']?.toString() ?? Get.arguments?['uid']?.toString() ?? ''),
    );
    Get.lazyPut<EntityHubController>(
      () => Get.find<TeacherHubController>(),
    );
  }
}
