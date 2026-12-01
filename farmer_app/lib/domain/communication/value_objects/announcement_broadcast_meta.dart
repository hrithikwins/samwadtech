enum AnnouncementCategory {
  templeUpdate,
  festivalUpdate,
  volunteerCall,
  courseUpdate,
  emergencyAlert,
  general,
}

enum AnnouncementPriority {
  low,
  medium,
  high,
  urgent,
}

class AnnouncementAudience {
  final List<String>? roles;
  final List<String>? locations;
  final List<String>? specificUserIds;
  final bool isPublic;

  AnnouncementAudience({
    this.roles,
    this.locations,
    this.specificUserIds,
    this.isPublic = true,
  });
}

enum BroadcastTarget {
  organization,
  community,
  region,
  platform,
}

class BroadcastAudience {
  final List<String>? targetEntityIds;
  final List<String>? interestCategories;

  BroadcastAudience({
    this.targetEntityIds,
    this.interestCategories,
  });
}
