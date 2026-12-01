import 'package:get/get.dart';
import '../controllers/learning_hub_controller.dart';
import '../../../data/services/learning_aggregate_service.dart';
import '../../../data/services/learning_api_service.dart';

class LearningHubBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LearningAggregateService>(() => LearningAggregateService());
    Get.lazyPut<LearningApiService>(() => LearningApiService());
    Get.lazyPut<LearningHubController>(() => LearningHubController());
  }
}
