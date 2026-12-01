import 'package:get/get.dart';
import '../../../data/services/event_aggregate_service.dart';
import '../controllers/events_controller.dart';
import '../views/event_details_view.dart';

class EventsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EventAggregateService>(
      () => EventAggregateService(),
    );
    Get.lazyPut<EventsController>(
      () => EventsController(),
    );
    Get.lazyPut<EventDetailsController>(
      () => EventDetailsController(),
    );
  }
}
