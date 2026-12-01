import 'package:get/get.dart';
import '../../discovery/controllers/discovery_controller.dart';
import '../controllers/sacred_controller.dart';
import '../controllers/sacred_store_controller.dart';

class SacredBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SacredController>(() => SacredController());
    Get.lazyPut<SacredStoreController>(() => SacredStoreController());
    Get.lazyPut<DiscoveryController>(() => DiscoveryController());
  }
}
