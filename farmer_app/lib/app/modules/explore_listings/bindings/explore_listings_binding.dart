import 'package:get/get.dart';

import '../controllers/explore_listings_controller.dart';

class ExploreListingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExploreListingsController>(() => ExploreListingsController());
  }
}
