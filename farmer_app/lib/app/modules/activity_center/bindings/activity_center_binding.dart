import 'package:get/get.dart';
import '../controllers/activity_center_controller.dart';

class ActivityCenterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ActivityCenterController>(() => ActivityCenterController());
  }
}
