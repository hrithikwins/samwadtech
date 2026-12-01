import 'package:get/get.dart';

import '../../auth/controllers/auth_controller.dart';
import '../controllers/platform_entry_controller.dart';

class PlatformEntryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
    Get.lazyPut<PlatformEntryController>(() => PlatformEntryController());
  }
}
