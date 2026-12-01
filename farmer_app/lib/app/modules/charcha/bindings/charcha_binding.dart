import 'package:get/get.dart';
import '../controllers/charcha_controller.dart';

class CharchaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CharchaController>(() => CharchaController());
  }
}
