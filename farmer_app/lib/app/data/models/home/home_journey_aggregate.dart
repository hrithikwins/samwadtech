import '../../models/pilgrimage/dharma_passport.dart';
import '../../models/discovery_engine.dart';

class HomeJourneyAggregate {
  final String userName;
  final String dharmaLevel;
  final String currentJourneyStage;
  final DharmaPassport? passport;
  final DiscoveryProfile? discoveryProfile;
  final List<Recommendation> recommendations;
  final List<NearbyEntity> nearbyEntities;
  final List<UpcomingActivity> upcomingActivities;
  final List<dynamic> dharmaFeed; // Using dynamic for now, can be Activity entities
  final SeasonalDharma? seasonalDharma;
  final JourneySnapshot snapshot;

  HomeJourneyAggregate({
    required this.userName,
    required this.dharmaLevel,
    required this.currentJourneyStage,
    this.passport,
    this.discoveryProfile,
    this.recommendations = const [],
    this.nearbyEntities = const [],
    this.upcomingActivities = const [],
    this.dharmaFeed = const [],
    this.seasonalDharma,
    required this.snapshot,
  });
}

class UpcomingActivity {
  final String id;
  final String title;
  final DateTime startTime;
  final String type; // e.g., 'EVENT', 'VOLUNTEER', 'COURSE', 'PILGRIMAGE'
  final String location;

  UpcomingActivity({
    required this.id,
    required this.title,
    required this.startTime,
    required this.type,
    required this.location,
  });
}

class SeasonalDharma {
  final String title;
  final String description;
  final String festivalName;
  final DateTime date;
  final List<String> suggestions;

  SeasonalDharma({
    required this.title,
    required this.description,
    required this.festivalName,
    required this.date,
    this.suggestions = const [],
  });
}

class JourneySnapshot {
  final int organizationsFollowed;
  final double volunteerHours;
  final int pilgrimagesCompleted;
  final int coursesInProgress;
  final int achievementsUnlocked;
  final int communitiesJoined;

  JourneySnapshot({
    this.organizationsFollowed = 0,
    this.volunteerHours = 0.0,
    this.pilgrimagesCompleted = 0,
    this.coursesInProgress = 0,
    this.achievementsUnlocked = 0,
    this.communitiesJoined = 0,
  });
}
