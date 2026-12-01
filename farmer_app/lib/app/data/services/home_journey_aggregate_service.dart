import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../models/home/home_journey_aggregate.dart';
import '../models/discovery_engine.dart';
import 'database_service.dart';

class HomeJourneyAggregateService extends GetxService {
  final DatabaseService _db = DatabaseService.to;

  Future<void> _ensureTables() async {
    // Database schema is managed server-side via Phoenix migrations
  }

  Future<void> _seedData(int userId) async {
    try {
      final feedCount = await _db.crudCount('home_feed_items');
      if (feedCount == 0) {
        await _db.crudCreate('home_feed_items', {
          'user_id': userId,
          'organization_id': 'kashi-vishwanath',
          'title': 'Ganga Aarti Timings Updated',
          'subtitle': 'Daily schedule for evening aarti has been updated.',
          'feed_type': 'update',
        });
        await _db.crudCreate('home_feed_items', {
          'user_id': userId,
          'organization_id': 'iskcon-mumbai',
          'title': 'New Bhagavad Gita Study Group',
          'subtitle': 'Join the online study group starting this week.',
          'feed_type': 'event',
        });
      }

      final recCount = await _db.crudCount('home_recommendations');
      if (recCount == 0) {
        await _db.crudCreate('home_recommendations', {
          'user_id': userId,
          'entity_type': 'volunteer_opportunity',
          'title': 'Join Temple Seva',
          'description': 'Matches your interest in Seva',
          'priority': 'high',
          'source': 'nearby',
          'confidence_score': 0.9,
        });
        await _db.crudCreate('home_recommendations', {
          'user_id': userId,
          'entity_type': 'course',
          'title': 'Continue Vedic Studies',
          'description': 'Pick up where you left off',
          'priority': 'medium',
          'source': 'algorithmic',
          'confidence_score': 0.85,
        });
      }

      final seasCount = await _db.crudCount('seasonal_dharma');
      if (seasCount == 0) {
        await _db.crudCreate('seasonal_dharma', {
          'title': 'Upcoming Festival',
          'description': 'Prepare for the upcoming celebrations.',
          'festival_name': 'Mahashivratri',
          'suggestions': 'Fast,Meditation,Visit Shiva Temple',
        });
      }
    } catch (e) {
      debugPrint('Home seed error: $e');
    }
  }

  Future<HomeJourneyAggregate> getHomeData(String userId) async {
    final userIdInt = int.tryParse(userId) ?? 1;
    await _ensureTables();
    await _seedData(userIdInt);

    final snapshot = await _fetchSnapshot(userIdInt);
    final recs = await _fetchRecommendations(userIdInt);
    final nearby = await _fetchNearby(userIdInt);
    final activities = await _fetchUpcomingActivities(userIdInt);
    final seasonal = await _fetchSeasonalDharma();
    final feed = await _fetchFeedItems(userIdInt);

    return HomeJourneyAggregate(
      userName: await _fetchUserName(userIdInt),
      dharmaLevel: 'Explorer',
      currentJourneyStage: 'Active Seeker',
      snapshot: snapshot,
      recommendations: recs,
      nearbyEntities: nearby,
      upcomingActivities: activities,
      seasonalDharma: seasonal,
      dharmaFeed: feed,
    );
  }

  Future<String> _fetchUserName(int userId) async {
    try {
      final res = await _db.crudGet(
        'dharma_users',
        queryParams: {'id': userId.toString()},
        limit: 1,
      );
      if (res.isNotEmpty) return res.first.toColumnMap()['name']?.toString() ?? 'Yatri';
    } catch (_) {}
    return 'Yatri';
  }

  Future<JourneySnapshot> _fetchSnapshot(int userId) async {
    try {
      final orgs = await _db.crudCount('follows', queryParams: {'user_id': userId.toString()});

      double hours = 0;
      try {
        final logs = await _db.crudGet('sadhana_logs', queryParams: {
          'user_id': userId.toString(),
          'log_type': 'volunteer',
        });
        for (final r in logs) {
          hours += (r.toColumnMap()['value'] as num?)?.toDouble() ?? 0.0;
        }
      } catch (_) {}

      final yatras = await _db.crudCount('passport_entries', queryParams: {'user_id': userId.toString()});
      final courses = await _db.crudCount('passport_entries', queryParams: {'user_id': userId.toString()});
      final badges = await _db.crudCount('sadhana_achievements', queryParams: {'user_id': userId.toString()});
      final sanghas = await _db.crudCount('user_organization_memberships', queryParams: {'user_id': userId.toString()});

      return JourneySnapshot(
        organizationsFollowed: orgs,
        volunteerHours: hours,
        pilgrimagesCompleted: yatras,
        coursesInProgress: courses,
        achievementsUnlocked: badges,
        communitiesJoined: sanghas,
      );
    } catch (e) {
      debugPrint('Snapshot fetch error: $e');
      return JourneySnapshot(
        organizationsFollowed: 0,
        volunteerHours: 0,
        pilgrimagesCompleted: 0,
        coursesInProgress: 0,
        achievementsUnlocked: 0,
        communitiesJoined: 0,
      );
    }
  }

  Future<List<Recommendation>> _fetchRecommendations(int userId) async {
    try {
      final res = await _db.crudGet(
        'home_recommendations',
        queryParams: {'user_id': userId.toString(), 'is_active': 'true'},
        limit: 5,
      );
      return res.map((r) {
        final col = r.toColumnMap();
        return Recommendation(
          id: col['id']?.toString() ?? '',
          targetUserId: userId.toString(),
          entityType: _parseEntityType(col['entity_type']?.toString() ?? ''),
          entityId: col['entity_id']?.toString() ?? '',
          priority: _parsePriority(col['priority']?.toString() ?? ''),
          source: _parseSource(col['source']?.toString() ?? ''),
          reasons: [RecommendationReason(description: col['description']?.toString() ?? '')],
          confidenceScore: (col['confidence_score'] as num?)?.toDouble() ?? 0.5,
          generatedAt: col['generated_at'] is DateTime ? col['generated_at'] as DateTime : DateTime.now(),
        );
      }).toList();
    } catch (e) {
      debugPrint('Recommendations fetch error: $e');
      return [];
    }
  }

  DiscoveryEntityType _parseEntityType(String t) {
    switch (t) {
      case 'temple': return DiscoveryEntityType.temple;
      case 'event': return DiscoveryEntityType.event;
      case 'course': return DiscoveryEntityType.course;
      case 'volunteer_opportunity': return DiscoveryEntityType.volunteerOpportunity;
      default: return DiscoveryEntityType.temple;
    }
  }

  RecommendationPriority _parsePriority(String p) {
    switch (p) {
      case 'high': return RecommendationPriority.high;
      case 'medium': return RecommendationPriority.medium;
      case 'low': return RecommendationPriority.low;
      default: return RecommendationPriority.medium;
    }
  }

  RecommendationSource _parseSource(String s) {
    switch (s) {
      case 'nearby': return RecommendationSource.nearby;
      case 'social': return RecommendationSource.social;
      case 'manual': return RecommendationSource.manual;
      default: return RecommendationSource.algorithmic;
    }
  }

  Future<List<NearbyEntity>> _fetchNearby(int userId) async {
    try {
      final res = await _db.crudGet('nearby_entities', limit: 5);
      return res.map((r) {
        final col = r.toColumnMap();
        return NearbyEntity(
          entityId: col['entity_id']?.toString() ?? '',
          entityType: DiscoveryEntityType.temple,
          distanceInMeters: (col['distance_m'] as num?)?.toDouble() ?? 0,
          contextualData: {},
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<UpcomingActivity>> _fetchUpcomingActivities(int userId) async {
    try {
      final res = await _db.crudGet(
        'events',
        queryParams: {'user_id': userId.toString()},
        limit: 5,
      );
      if (res.isNotEmpty) {
        return res.map((r) {
          final col = r.toColumnMap();
          return UpcomingActivity(
            id: col['id']?.toString() ?? '',
            title: col['title']?.toString() ?? '',
            startTime: col['start_time'] is DateTime ? col['start_time'] as DateTime : DateTime.now(),
            type: (col['event_type']?.toString() ?? 'EVENT').toUpperCase(),
            location: col['location_name']?.toString() ?? '',
          );
        }).toList();
      }
    } catch (_) {}
    try {
      final res = await _db.crudGet('events', limit: 5);
      return res.map((r) {
        final col = r.toColumnMap();
        return UpcomingActivity(
          id: col['id']?.toString() ?? '',
          title: col['title']?.toString() ?? '',
          startTime: col['start_time'] is DateTime ? col['start_time'] as DateTime : DateTime.now(),
          type: 'EVENT',
          location: col['location_name']?.toString() ?? '',
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<SeasonalDharma> _fetchSeasonalDharma() async {
    try {
      final res = await _db.crudGet(
        'seasonal_dharma',
        queryParams: {'is_active': 'true'},
        limit: 1,
      );
      if (res.isNotEmpty) {
        final col = res.first.toColumnMap();
        final suggestionsStr = col['suggestions']?.toString() ?? '';
        return SeasonalDharma(
          title: col['title']?.toString() ?? '',
          description: col['description']?.toString() ?? '',
          festivalName: col['festival_name']?.toString() ?? 'Upcoming Festival',
          date: col['event_date'] is DateTime ? col['event_date'] as DateTime : DateTime.now(),
          suggestions: suggestionsStr.isNotEmpty ? suggestionsStr.split(',') : [],
        );
      }
    } catch (_) {}
    return SeasonalDharma(
      title: 'Upcoming Festival',
      description: 'Stay tuned for upcoming celebrations.',
      festivalName: 'Tithi',
      date: DateTime.now(),
      suggestions: [],
    );
  }

  Future<List<Map<String, dynamic>>> _fetchFeedItems(int userId) async {
    try {
      final res = await _db.crudGet(
        'home_feed_items',
        queryParams: {'user_id': userId.toString()},
        limit: 10,
      );
      return res.map((r) {
        final col = r.toColumnMap();
        return {
          'title': col['title']?.toString() ?? '',
          'subtitle': col['subtitle']?.toString() ?? '',
          'feed_type': col['feed_type']?.toString() ?? 'update',
          'created_at': col['created_at'],
          'icon_name': col['icon_name']?.toString() ?? 'notifications',
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }
}
