class GivingProfile {
  final String userId;
  final DateTime firstDonationDate;
  final int yearsSupporting;
  final List<String> supportedOrganizations;
  final List<String> followedCauses;
  final Map<String, double> aggregatedImpact; // e.g., {'Meals': 120, 'Students': 2}
  final List<GivingMilestone> milestones;
  final double lifetimeSevaValue;

  GivingProfile({
    required this.userId,
    required this.firstDonationDate,
    this.yearsSupporting = 0,
    this.supportedOrganizations = const [],
    this.followedCauses = const [],
    this.aggregatedImpact = const {},
    this.milestones = const [],
    this.lifetimeSevaValue = 0.0,
  });
}

class GivingMilestone {
  final String title;
  final String description;
  final DateTime reachedAt;
  final String type; // IMPACT, RECOGNITION, ANNIVERSARY

  GivingMilestone({
    required this.title,
    required this.description,
    required this.reachedAt,
    required this.type,
  });
}
