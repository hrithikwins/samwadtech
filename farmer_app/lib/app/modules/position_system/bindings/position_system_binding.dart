import 'package:get/get.dart';

import '../controllers/position_system_controller.dart';

class PositionSystemBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PositionSystemController>(() => PositionSystemController());
  }
}
