enum EntityType {
  temple,
  ashram,
  gurukul,
  event,
  studyCircle,
  teacher,
  community,
  mission;

  String get label {
    switch (this) {
      case EntityType.temple:
        return 'Temple';
      case EntityType.ashram:
        return 'Ashram';
      case EntityType.gurukul:
        return 'Gurukul';
      case EntityType.event:
        return 'Event';
      case EntityType.studyCircle:
        return 'Study Circle';
      case EntityType.teacher:
        return 'Teacher';
      case EntityType.community:
        return 'Community';
      case EntityType.mission:
        return 'Mission';
    }
  }

  String get routePrefix {
    switch (this) {
      case EntityType.temple:
        return '/hub/temple';
      case EntityType.ashram:
        return '/hub/ashram';
      case EntityType.gurukul:
        return '/hub/gurukul';
      case EntityType.event:
        return '/hub/event';
      case EntityType.studyCircle:
        return '/hub/study-circle';
      case EntityType.teacher:
        return '/hub/teacher';
      case EntityType.community:
        return '/hub/community';
      case EntityType.mission:
        return '/hub/mission';
    }
  }

  String get iconAsset {
    switch (this) {
      case EntityType.temple:
        return 'temple';
      case EntityType.ashram:
        return 'ashram';
      case EntityType.gurukul:
        return 'school';
      case EntityType.event:
        return 'event';
      case EntityType.studyCircle:
        return 'group';
      case EntityType.teacher:
        return 'person';
      case EntityType.community:
        return 'community';
      case EntityType.mission:
        return 'mission';
    }
  }
}
