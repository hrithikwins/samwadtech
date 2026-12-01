import 'package:get/get.dart';

import '../../../data/services/learning_aggregate_service.dart';
import '../controllers/passport_controller.dart';

class PassportBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<LearningAggregateService>()) {
      Get.lazyPut<LearningAggregateService>(() => LearningAggregateService());
    }
    Get.lazyPut<PassportController>(() => PassportController());
  }
}
