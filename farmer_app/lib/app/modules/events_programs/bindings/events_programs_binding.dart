import 'package:get/get.dart';

import '../controllers/events_programs_controller.dart';

class EventsProgramsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EventsProgramsController>(() => EventsProgramsController());
  }
}
