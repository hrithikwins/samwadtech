import 'package:get/get.dart';

import '../../../data/services/home_journey_aggregate_service.dart';
import '../../../data/services/learning_aggregate_service.dart';
import '../../../data/services/learning_api_service.dart';
import '../../../data/services/passport_service.dart';
import '../../auth/controllers/auth_controller.dart';

import '../../communication/controllers/communication_controller.dart';
import '../../discover/controllers/discover_controller.dart';
import '../../discovery/controllers/discovery_controller.dart';
import '../../events/controllers/events_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../learning/controllers/learning_hub_controller.dart';
import '../../passport/controllers/passport_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../sacred/controllers/sacred_controller.dart';
import '../../sangha/controllers/sangha_controller.dart';
import '../../charcha/controllers/charcha_controller.dart';
import '../controllers/root_controller.dart';

class RootBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LearningAggregateService>(() => LearningAggregateService());
    Get.lazyPut<LearningApiService>(() => LearningApiService());
    Get.lazyPut<PassportService>(() => PassportService());
    Get.lazyPut<HomeJourneyAggregateService>(() => HomeJourneyAggregateService());
    Get.lazyPut<RootController>(() => RootController());
    Get.lazyPut<PassportController>(() => PassportController());
    Get.lazyPut<AuthController>(() => AuthController());
    Get.lazyPut<ProfileController>(() => ProfileController());
    Get.lazyPut<SacredController>(() => SacredController());
    Get.lazyPut<DiscoverController>(() => DiscoverController());
    Get.lazyPut<DiscoveryController>(() => DiscoveryController());
    Get.lazyPut<CommunicationController>(() => CommunicationController());
    Get.lazyPut<LearningHubController>(() => LearningHubController());
    Get.lazyPut<HomeController>(() => HomeController());

    Get.lazyPut<SanghaController>(() => SanghaController());
    Get.lazyPut<CharchaController>(() => CharchaController());
    Get.lazyPut<EventsController>(() => EventsController());
  }
}
