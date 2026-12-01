import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/services/volunteer_aggregate_service.dart';
import 'package:dharma_kendra/app/data/repositories/volunteer_repository_impl.dart';
import 'package:dharma_kendra/app/modules/auth/controllers/auth_controller.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_opportunity.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_profile.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_hours.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_contracts.dart';

class VolunteerPoolController extends GetxController {
  final _hoursRepo = VolunteerHoursRepositoryImpl();
  final VolunteerAggregateService _aggregateService = VolunteerAggregateService.to;
  final AuthController _authController = Get.find<AuthController>();

  final title = 'Seva Hub';
  final subtitle = 'Your journey of Seva and contribution to the Dharma ecosystem.';

  final Rx<VolunteerSummary?> summary = Rx<VolunteerSummary?>(null);
  final Rx<VolunteerIdentity?> identity = Rx<VolunteerIdentity?>(null);
  final RxList<VolunteerRelationship> myOrganizations = <VolunteerRelationship>[].obs;
  final RxList<VolunteerOpportunity> availableOpportunities = <VolunteerOpportunity>[].obs;

  final isLoading = false.obs;

  String get userId => _authController.currentUser.value?.id ?? 'guest';

  Future<void> joinOpportunity(String opportunityId) async {
    try {
      // Persistence logic here (Architecture only for MVP phase)
      Get.snackbar('Seva Joined', 'You have successfully joined the opportunity.');
      await loadData();
    } catch (e) {
      Get.snackbar('Error', 'Could not join opportunity.');
    }
  }

  Future<void> logHours(String opportunityId, double hours) async {
    try {
      final session = VolunteerSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        volunteerId: userId,
        opportunityId: opportunityId,
        startTime: DateTime.now().subtract(Duration(minutes: (hours * 60).toInt())),
        endTime: DateTime.now(),
        status: 'completed',
      );

      await _hoursRepo.recordSession(session);

      final record = VolunteerTimeRecord(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        sessionId: session.id,
        durationInHours: hours,
        recordedAt: DateTime.now(),
      );

      await _hoursRepo.recordTime(record);

      Get.snackbar('Success', 'Seva hours logged successfully.');
      await loadData();
    } catch (e) {
      Get.snackbar('Error', 'Could not log hours.');
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    if (userId == 'guest') return;

    isLoading.value = true;
    try {
      final data = await _aggregateService.getVolunteerHubData(userId);

      summary.value = data['summary'] as VolunteerSummary;
      identity.value = data['identity'] as VolunteerIdentity;
      myOrganizations.assignAll(data['organizations'] as List<VolunteerRelationship>);
      availableOpportunities.assignAll(data['opportunities'] as List<VolunteerOpportunity>);
    } catch (e) {
      // ignore
    } finally {
      isLoading.value = false;
    }
  }
}
