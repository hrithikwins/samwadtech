import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/repositories/volunteer_repository_impl.dart';
import 'package:dharma_kendra/app/data/services/volunteer_aggregate_service.dart';

import '../controllers/volunteer_pool_controller.dart';

class VolunteerPoolBinding extends Bindings {
  @override
  void dependencies() {
    final volunteerRepo = VolunteerRepositoryImpl();
    final oppRepo = VolunteerOpportunityRepositoryImpl();
    final hoursRepo = VolunteerHoursRepositoryImpl();
    final impactRepo = VolunteerImpactRepositoryImpl();

    Get.lazyPut<VolunteerAggregateService>(
      () => VolunteerAggregateService(
        volunteerRepo,
        oppRepo,
        hoursRepo,
        impactRepo,
      ),
    );

    Get.lazyPut<VolunteerPoolController>(() => VolunteerPoolController());
  }
}
