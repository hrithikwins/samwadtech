class AvailabilityWindow {
  final String id;
  final String profileId;
  final int dayOfWeek; // 1-7
  final String startTime; // "HH:mm"
  final String endTime; // "HH:mm"
  final bool isRecurring;

  const AvailabilityWindow({
    required this.id,
    required this.profileId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.isRecurring = true,
  });
}
