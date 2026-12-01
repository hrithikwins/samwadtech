import 'package:get/get.dart';

import '../../../core/values/localization_controller.dart';
import '../../../data/services/home_journey_aggregate_service.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeJourneyAggregateService>(() => HomeJourneyAggregateService());
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<LocalizationController>(() => LocalizationController());
  }
}
