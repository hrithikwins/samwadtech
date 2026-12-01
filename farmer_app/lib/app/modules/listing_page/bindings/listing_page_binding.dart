import 'package:get/get.dart';

import '../controllers/listing_page_controller.dart';

class ListingPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListingPageController>(() => ListingPageController());
  }
}
