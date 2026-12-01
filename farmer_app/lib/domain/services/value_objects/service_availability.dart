import 'package:dharma_kendra/domain/services/value_objects/availability_profile.dart';
import 'package:dharma_kendra/domain/services/value_objects/service_schedule.dart';

class ServiceAvailability {
  final String profileId;
  final AvailabilityProfile profile;
  final ServiceSchedule schedule;

  const ServiceAvailability({
    required this.profileId,
    required this.profile,
    required this.schedule,
  });
}
