import 'package:get/get.dart';

import '../controllers/school_listing_controller.dart';

class SchoolListingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SchoolListingController>(() => SchoolListingController());
  }
}
