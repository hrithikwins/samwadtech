import 'package:get/get.dart';
import '../controllers/ashram_management_controller.dart';

class AshramManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AshramManagementController>(
      () => AshramManagementController(),
    );
  }
}
