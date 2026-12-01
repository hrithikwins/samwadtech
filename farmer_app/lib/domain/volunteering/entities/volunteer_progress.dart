class VolunteerProgress {
  final String userId;
  final int totalHours;
  final List<String> completedTasks;

  VolunteerProgress({
    required this.userId,
    this.totalHours = 0,
    this.completedTasks = const [],
  });
}
