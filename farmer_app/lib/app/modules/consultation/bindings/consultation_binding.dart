import 'package:get/get.dart';
import '../../../data/services/consultation/consultation_service.dart';
import '../controllers/consultation_room_controller.dart';

class ConsultationBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ConsultationAggregateService>()) {
      Get.lazyPut<ConsultationAggregateService>(() => ConsultationAggregateService());
    }
    Get.lazyPut<ConsultationRoomController>(() => ConsultationRoomController());
  }
}
