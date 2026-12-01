class OrganizationHubData {
  final String id;
  final String name;
  final String? logoUrl;
  final String? coverUrl;
  final String description;
  final String tradition;
  final String location;
  final bool isVerified;

  final int memberCount;
  final int volunteerCount;

  final List<Map<String, dynamic>> members;
  final List<Map<String, dynamic>> volunteers;
  final List<Map<String, dynamic>> activities;
  final List<Map<String, dynamic>> events;
  final List<Map<String, dynamic>> volunteerOpportunities;
  final List<Map<String, dynamic>> learningPrograms;
  final List<Map<String, dynamic>> pilgrimages;
  final List<Map<String, dynamic>> teachers;
  final List<Map<String, dynamic>> contributions;

  OrganizationHubData({
    required this.id,
    required this.name,
    this.logoUrl,
    this.coverUrl,
    required this.description,
    required this.tradition,
    required this.location,
    this.isVerified = false,
    this.memberCount = 0,
    this.volunteerCount = 0,
    this.members = const [],
    this.volunteers = const [],
    this.activities = const [],
    this.events = const [],
    this.volunteerOpportunities = const [],
    this.learningPrograms = const [],
    this.pilgrimages = const [],
    this.teachers = const [],
    this.contributions = const [],
  });
}
