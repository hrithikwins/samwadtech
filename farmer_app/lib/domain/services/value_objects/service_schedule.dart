class ServiceSchedule {
  final String id;
  final String serviceProfileId;
  final List<String> activeWindowIds;
  final Map<DateTime, bool> overrides; // date -> isAvailable

  const ServiceSchedule({
    required this.id,
    required this.serviceProfileId,
    this.activeWindowIds = const [],
    this.overrides = const {},
  });
}
