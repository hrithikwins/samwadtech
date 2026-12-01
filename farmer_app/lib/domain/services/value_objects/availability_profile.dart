import 'package:dharma_kendra/domain/services/value_objects/availability_window.dart';

enum ServiceMode { online, offline, hybrid }

class AvailabilityProfile {
  final String id;
  final String serviceProfileId;
  final List<AvailabilityWindow> windows;
  final ServiceMode mode;

  const AvailabilityProfile({
    required this.id,
    required this.serviceProfileId,
    this.windows = const [],
    required this.mode,
  });
}
