import 'package:get/get.dart';

import '../controllers/platform_admin_controller.dart';

class PlatformAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlatformAdminController>(() => PlatformAdminController());
  }
}
