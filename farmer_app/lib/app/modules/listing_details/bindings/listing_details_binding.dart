import 'package:get/get.dart';
import 'package:dharma_kendra/app/modules/listing_details/controllers/listing_details_controller.dart';
import 'package:dharma_kendra/app/modules/pilgrimage/controllers/pilgrimage_controller.dart';
import 'package:dharma_kendra/domain/pilgrimage/interfaces/pilgrimage_engine.dart';
import 'package:dharma_kendra/app/data/services/pilgrimage_aggregate_service_impl.dart';

class ListingDetailsBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure Pilgrimage engine and controller are available for temple visit status
    if (!Get.isRegistered<PilgrimageEngine>()) {
      Get.lazyPut<PilgrimageEngine>(() => PilgrimageAggregateServiceImpl());
    }
    if (!Get.isRegistered<PilgrimageController>()) {
      Get.lazyPut<PilgrimageController>(() => PilgrimageController());
    }

    Get.lazyPut<ListingDetailsController>(() => ListingDetailsController());
  }
}
