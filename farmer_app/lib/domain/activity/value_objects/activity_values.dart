enum ActivityType {
  system,
  user,
  organization,
  milestone,
  achievement,
  volunteer,
  pilgrimage,
  donation,
  learning,
  community,
  event,
}

enum ActivitySource {
  identityEngine,
  organizationEngine,
  volunteerEngine,
  pilgrimageEngine,
  achievementEngine,
  donationEngine,
  learningEngine,
  communityEngine,
  serviceProviderEngine,
  eventEngine,
}

enum ActivityVisibility {
  public,
  private,
  connectionsOnly,
  organizationOnly,
}

class ActivityTarget {
  final String id;
  final String type;

  ActivityTarget({required this.id, required this.type});
}

class ActivityMetadata {
  final Map<String, dynamic> data;

  ActivityMetadata(this.data);
}
