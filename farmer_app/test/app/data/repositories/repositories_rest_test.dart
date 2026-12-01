import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:dharma_kendra/app/data/services/database_service.dart';
import 'package:dharma_kendra/app/data/services/secure_config.dart';
import 'package:dharma_kendra/app/data/repositories/community_repository.dart';
import 'package:dharma_kendra/app/data/repositories/volunteer_repository_impl.dart';
import 'package:dharma_kendra/app/data/repositories/event_repository_impl.dart';
import 'package:dharma_kendra/domain/community/entities/community.dart';
import 'package:dharma_kendra/domain/community/entities/community_type.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_profile.dart';
import 'package:dharma_kendra/domain/events/value_objects/event_status.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await SecureConfig.loadAndValidate();
  });

  group('DatabaseService CRUD Extensions Test', () {
    late DatabaseService db;
    late List<http.Request> recordedRequests;

    setUp(() {
      Get.reset();
      recordedRequests = [];

      final mockClient = MockClient((request) async {
        recordedRequests.add(request);
        final path = request.url.path;

        if (path == '/api/v1/crud/test_table/101' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'columns': ['id', 'name'],
              'rows': [
                [101, 'Test Item 101']
              ]
            }),
            200,
          );
        }

        if (path == '/api/v1/crud/test_table/101' && request.method == 'DELETE') {
          return http.Response(jsonEncode({'success': true, 'message': 'Record deleted'}), 200);
        }

        if (path == '/api/v1/crud/test_table' && request.method == 'DELETE') {
          return http.Response(jsonEncode({'success': true, 'deleted_count': 3}), 200);
        }

        return http.Response(jsonEncode({'columns': [], 'rows': []}), 200);
      });

      db = Get.put(DatabaseService());
      db.client = mockClient;
    });

    test('crudGetById requests GET /api/v1/crud/:table/:id', () async {
      final res = await db.crudGetById('test_table', 101);
      expect(res.isNotEmpty, true);
      expect(res.first['name'], 'Test Item 101');
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/crud/test_table/101');
    });

    test('crudDelete requests DELETE /api/v1/crud/:table/:id', () async {
      final ok = await db.crudDelete('test_table', 101);
      expect(ok, true);
      expect(recordedRequests.last.method, 'DELETE');
      expect(recordedRequests.last.url.path, '/api/v1/crud/test_table/101');
    });

    test('crudDeleteWhere requests DELETE /api/v1/crud/:table with query params', () async {
      final ok = await db.crudDeleteWhere('test_table', {'user_id': 55, 'status': 'inactive'});
      expect(ok, true);
      expect(recordedRequests.last.method, 'DELETE');
      expect(recordedRequests.last.url.path, '/api/v1/crud/test_table');
      expect(recordedRequests.last.url.queryParameters['user_id'], '55');
      expect(recordedRequests.last.url.queryParameters['status'], 'inactive');
    });
  });

  group('CommunityRepository REST Integration Test', () {
    late DatabaseService db;
    late CommunityRepository repo;
    late List<http.Request> recordedRequests;

    setUp(() {
      Get.reset();
      recordedRequests = [];

      final mockClient = MockClient((request) async {
        recordedRequests.add(request);
        final path = request.url.path;

        if (path == '/api/v1/crud/communities' && request.method == 'GET') {
          final idParam = request.url.queryParameters['id'];
          if (idParam == 'c-1') {
            return http.Response(
              jsonEncode({
                'columns': ['id', 'name', 'description', 'type', 'organization_id', 'parent_community_id', 'metadata', 'created_at'],
                'rows': [
                  ['c-1', 'Vedic Chanting Circle', 'Study and recite mantras', 'studyCircle', 'org-1', null, {'purpose': 'mantras'}, '2026-09-01T00:00:00Z']
                ]
              }),
              200,
            );
          }
          if (idParam != null) {
            return http.Response(
              jsonEncode({'columns': ['id', 'name'], 'rows': []}),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'columns': ['id', 'name', 'description', 'type', 'organization_id', 'parent_community_id', 'metadata', 'created_at'],
              'rows': [
                ['c-1', 'Vedic Chanting Circle', 'Study and recite mantras', 'studyCircle', 'org-1', null, {}, '2026-09-01T00:00:00Z'],
                ['c-2', 'Yoga & Meditation', 'Daily practice', 'practice', 'org-1', null, {}, '2026-09-02T00:00:00Z']
              ]
            }),
            200,
          );
        }

        if (path == '/api/v1/crud/communities' && request.method == 'POST') {
          return http.Response(
            jsonEncode({
              'columns': ['id', 'name'],
              'rows': [
                ['c-new', 'New Community']
              ]
            }),
            200,
          );
        }

        return http.Response(jsonEncode({'columns': [], 'rows': []}), 200);
      });

      db = Get.put(DatabaseService());
      db.client = mockClient;
      repo = CommunityRepository();
    });

    test('getById fetches community via /api/v1/crud/communities', () async {
      final comm = await repo.getById('c-1');
      expect(comm, isNotNull);
      expect(comm!.id, 'c-1');
      expect(comm.name, 'Vedic Chanting Circle');
      expect(comm.type, CommunityType.studyCircle);
      expect(comm.purpose, 'mantras');
      expect(recordedRequests.last.url.path, '/api/v1/crud/communities');
      expect(recordedRequests.last.url.queryParameters['id'], 'c-1');
    });

    test('getAll fetches list via /api/v1/crud/communities', () async {
      final list = await repo.getAll();
      expect(list.length, 2);
      expect(list[0].id, 'c-1');
      expect(list[1].id, 'c-2');
      expect(recordedRequests.last.url.path, '/api/v1/crud/communities');
    });

    test('save creates community via /api/v1/crud/communities', () async {
      final newComm = Community(
        id: 'c-new',
        name: 'New Community',
        description: 'Description',
        type: CommunityType.studyCircle,
        createdAt: DateTime.now(),
      );
      await repo.save(newComm);
      expect(recordedRequests.any((r) => r.method == 'POST' && r.url.path == '/api/v1/crud/communities'), true);
    });
  });

  group('VolunteerRepositoryImpl REST Integration Test', () {
    late DatabaseService db;
    late VolunteerRepositoryImpl repo;
    late List<http.Request> recordedRequests;

    setUp(() {
      Get.reset();
      recordedRequests = [];

      final mockClient = MockClient((request) async {
        recordedRequests.add(request);
        final path = request.url.path;

        if (path == '/api/v1/crud/volunteer_profiles' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'columns': ['user_id', 'bio', 'interests', 'joined_at'],
              'rows': [
                ['u-1', 'Seva enthusiast', ['temple_service', 'annadanam'], '2026-09-01T00:00:00Z']
              ]
            }),
            200,
          );
        }

        if (path == '/api/v1/crud/volunteer_profiles' && request.method == 'POST') {
          return http.Response(
            jsonEncode({
              'columns': ['user_id'],
              'rows': [
                ['u-1']
              ]
            }),
            200,
          );
        }

        return http.Response(jsonEncode({'columns': [], 'rows': []}), 200);
      });

      db = Get.put(DatabaseService());
      db.client = mockClient;
      repo = VolunteerRepositoryImpl();
    });

    test('getProfile retrieves volunteer profile via /api/v1/crud/volunteer_profiles', () async {
      final profile = await repo.getProfile('u-1');
      expect(profile, isNotNull);
      expect(profile!.userId, 'u-1');
      expect(profile.bio, 'Seva enthusiast');
      expect(profile.interests, contains('annadanam'));
      expect(recordedRequests.last.url.path, '/api/v1/crud/volunteer_profiles');
      expect(recordedRequests.last.url.queryParameters['user_id'], 'u-1');
    });

    test('saveProfile posts to /api/v1/crud/volunteer_profiles', () async {
      final profile = VolunteerProfile(
        userId: 'u-2',
        bio: 'New volunteer',
        interests: ['teaching'],
        joinedAt: DateTime.now(),
      );
      await repo.saveProfile(profile);
      expect(recordedRequests.any((r) => r.url.path == '/api/v1/crud/volunteer_profiles'), true);
    });
  });

  group('EventRepositoryImpl REST Integration Test', () {
    late DatabaseService db;
    late EventRepositoryImpl repo;
    late List<http.Request> recordedRequests;

    setUp(() {
      Get.reset();
      recordedRequests = [];

      final mockClient = MockClient((request) async {
        recordedRequests.add(request);
        final path = request.url.path;

        if (path == '/api/v1/crud/event_categories') {
          return http.Response(
            jsonEncode({
              'columns': ['id', 'name'],
              'rows': [
                ['1', 'Festival'],
                ['2', 'Yatra']
              ]
            }),
            200,
          );
        }

        if (path == '/api/v1/crud/events') {
          final now = DateTime.now().add(const Duration(days: 2)).toIso8601String();
          return http.Response(
            jsonEncode({
              'columns': [
                'id',
                'title',
                'description',
                'category_id',
                'organization_id',
                'start_time',
                'end_time',
                'location_name',
                'status',
                'max_participants',
                'banner_url',
                'event_type',
                'meeting_url',
                'timezone',
                'is_free',
                'price_amount',
                'currency',
                'category_name',
                'metadata'
              ],
              'rows': [
                [
                  'evt-1',
                  'Maha Shivaratri Jagaran',
                  'All night vigilance and prayers',
                  '1',
                  'org-10',
                  now,
                  null,
                  'Kashi',
                  'published',
                  500,
                  null,
                  'festival',
                  null,
                  'Asia/Kolkata',
                  true,
                  0.0,
                  'INR',
                  'Festival',
                  {}
                ]
              ]
            }),
            200,
          );
        }

        return http.Response(jsonEncode({'columns': [], 'rows': []}), 200);
      });

      db = Get.put(DatabaseService());
      db.client = mockClient;
      repo = EventRepositoryImpl();
    });

    test('getEvent retrieves single event via /api/v1/crud/events', () async {
      final evt = await repo.getEvent('evt-1');
      expect(evt, isNotNull);
      expect(evt!.title, 'Maha Shivaratri Jagaran');
      expect(evt.status, EventStatus.published);
      expect(recordedRequests.any((r) => r.url.path == '/api/v1/crud/events'), true);
    });

    test('getUpcomingEvents fetches published events and sorts by startTime', () async {
      final events = await repo.getUpcomingEvents();
      expect(events.isNotEmpty, true);
      expect(events.first.title, 'Maha Shivaratri Jagaran');
    });

    test('getFestivals queries by category Festival', () async {
      final festivals = await repo.getFestivals();
      expect(festivals.isNotEmpty, true);
      expect(festivals.first.title, 'Maha Shivaratri Jagaran');
    });
  });
}
