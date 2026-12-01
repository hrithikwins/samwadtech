import 'package:get/get.dart';

import '../controllers/listing_admin_controller.dart';

class ListingAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListingAdminController>(() => ListingAdminController());
  }
}
