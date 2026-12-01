import 'package:get/get.dart';
import '../controllers/trust_management_controller.dart';

class TrustManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TrustManagementController>(
      () => TrustManagementController(),
    );
  }
}
