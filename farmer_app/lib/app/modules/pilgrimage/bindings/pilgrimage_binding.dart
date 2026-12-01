import 'package:get/get.dart';
import 'package:dharma_kendra/app/modules/pilgrimage/controllers/pilgrimage_controller.dart';
import 'package:dharma_kendra/domain/pilgrimage/interfaces/pilgrimage_engine.dart';
import 'package:dharma_kendra/app/data/services/pilgrimage_aggregate_service_impl.dart';

class PilgrimageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PilgrimageEngine>(() => PilgrimageAggregateServiceImpl());
    Get.lazyPut<PilgrimageController>(() => PilgrimageController());
  }
}
