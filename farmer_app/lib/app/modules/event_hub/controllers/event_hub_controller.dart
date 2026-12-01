import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/entity_hub/entity_hub_controller.dart';
import '../../../core/entity_hub/entity_type.dart';
import '../../../data/services/event_aggregate_service.dart';
import '../../auth/controllers/auth_controller.dart';

class EventHubController extends EntityHubController {
  final EventAggregateService _eventService = EventAggregateService.to;

  final eventAggregate = Rxn<EventAggregate>();
  final isRegistered = false.obs;
  final isCheckedIn = false.obs;
  final registrationError = Rxn<String>();

  EventHubController({required String eventId})
      : super(entityType: EntityType.event, entityId: eventId);

  @override
  Future<void> fetchAll() async {
    isLoading.value = true;
    try {
      await Future.wait([
        fetchEventDetails(),
        fetchOrganization(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchEventDetails() async {
    try {
      final aggregate = await _eventService.getEventDetails(entityId);
      eventAggregate.value = aggregate;
      if (aggregate != null) {
        final userId = _getUserId();
        isRegistered.value = aggregate.participants.any((p) {
          if (p is Map) {
            return p['userId'] == userId;
          }
          return false;
        });
      }
    } catch (e) {
      eventAggregate.value = null;
    }
  }

  Future<void> register() async {
    isLoading.value = true;
    registrationError.value = null;
    try {
      final userId = _getUserId();
      await _eventService.registerForEvent(entityId, userId);
      isRegistered.value = true;
      await fetchEventDetails();
      Get.snackbar('Success', 'Successfully registered for event');
    } catch (e) {
      registrationError.value = e.toString();
      Get.snackbar('Error', 'Failed to register: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkIn() async {
    isLoading.value = true;
    try {
      final userId = _getUserId();
      await _eventService.recordAttendance(entityId, userId);
      isCheckedIn.value = true;
      Get.snackbar('Success', 'Checked in successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to check in: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String _getUserId() {
    try {
      if (Get.isRegistered<AuthController>()) {
        final uid = Get.find<AuthController>().currentUserId;
        if (uid.isNotEmpty) return uid;
      }
      return GetStorage().read('user_id')?.toString() ?? '1';
    } catch (_) {
      return '1';
    }
  }
}
