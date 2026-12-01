import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:dharma_kendra/app/data/services/api_service.dart';
import 'package:dharma_kendra/app/data/services/database_service.dart';
import 'package:dharma_kendra/app/data/services/secure_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Configure environment
    await SecureConfig.loadAndValidate();
  });

  group('ApiService REST Migration Tests', () {
    late ApiService apiService;
    late List<http.Request> recordedRequests;

    setUp(() {
      Get.reset();
      recordedRequests = [];

      final mockClient = MockClient((request) async {
        recordedRequests.add(request);

        final path = request.url.path;

        // Settings
        if (path.startsWith('/api/v1/settings/connections/')) {
          return http.Response(jsonEncode({
            'success': true,
            'data': {'nickname': 'Mitra', 'theme_override': 'dark', 'notes': 'Friend'}
          }), 200);
        }
        if (path.startsWith('/api/v1/settings/lists/')) {
          if (request.method == 'POST') {
            return http.Response(jsonEncode({
              'success': true,
              'data': {'id': 'list-1', 'name': 'Favorites', 'color': '#ff0000'}
            }), 200);
          }
          return http.Response(jsonEncode({
            'success': true,
            'data': [
              {'id': 'list-1', 'name': 'Favorites', 'color': '#ff0000'}
            ]
          }), 200);
        }
        if (path.startsWith('/api/v1/settings/list/') && path.endsWith('/members')) {
          return http.Response(jsonEncode({
            'success': true,
            'data': [
              {'entity_type': 'temple', 'entity_id': 'temple-1'}
            ]
          }), 200);
        }
        if (path.startsWith('/api/v1/settings/list/')) {
          return http.Response(jsonEncode({'success': true}), 200);
        }
        if (path.startsWith('/api/v1/settings/')) {
          if (request.method == 'POST') {
            return http.Response(jsonEncode({'success': true}), 200);
          }
          return http.Response(jsonEncode({
            'success': true,
            'data': {'theme': 'dark', 'chat_lock_enabled': false}
          }), 200);
        }

        // Call logs
        if (path.startsWith('/api/v1/call-logs')) {
          if (request.method == 'POST') {
            return http.Response(jsonEncode({'success': true, 'data': {'id': 'call-1'}}), 200);
          }
          return http.Response(jsonEncode({
            'success': true,
            'data': [
              {'id': 'call-1', 'caller_id': 'user-1', 'callee_id': 'user-2', 'call_type': 'audio'}
            ]
          }), 200);
        }

        // Blocks and reports
        if (path == '/api/v1/reports') {
          return http.Response(jsonEncode({'success': true, 'data': {'id': 'rep-1'}}), 200);
        }
        if (path == '/api/v1/blocks' || path.startsWith('/api/v1/blocks/')) {
          if (request.method == 'GET') {
            return http.Response(jsonEncode({
              'success': true,
              'data': [
                {'blocked_entity_type': 'user', 'blocked_entity_id': 'bad-user', 'muted': false, 'reason': 'spam'},
                {'blocked_entity_type': 'user', 'blocked_entity_id': 'muted-user', 'muted': true, 'reason': 'muted'}
              ]
            }), 200);
          }
          return http.Response(jsonEncode({'success': true}), 200);
        }

        // Crud tables
        if (path == '/api/v1/crud/follows/count') {
          return http.Response(jsonEncode({'count': 5}), 200);
        }
        if (path == '/api/v1/crud/follows') {
          return http.Response(jsonEncode({
            'columns': ['entity_id', 'entity_type'],
            'rows': [
              ['temple-1', 'temple'],
              ['temple-2', 'temple']
            ]
          }), 200);
        }
        if (path == '/api/v1/crud/dharma_users/count') {
          return http.Response(jsonEncode({'count': 1}), 200);
        }
        if (path == '/api/v1/crud/dharma_users') {
          return http.Response(jsonEncode({
            'columns': ['id', 'name', 'role', 'category'],
            'rows': [
              [1, 'Devotee 1', 'SEEKER', 'standard'],
              [2, 'Devotee 2', 'ACHARYA', 'verified']
            ]
          }), 200);
        }
        if (path == '/api/v1/crud/institutions') {
          return http.Response(jsonEncode({
            'columns': ['id', 'name', 'type', 'address', 'description', 'website'],
            'rows': [
              [101, 'Kashi Vishwanath', 'temple', 'Varanasi', 'Historic Shiva temple', 'https://shrikashivishwanath.org']
            ]
          }), 200);
        }
        if (path == '/api/v1/crud/dharma_connection_requests') {
          return http.Response(jsonEncode({
            'columns': ['id', 'requester_user_id', 'target_user_id', 'status', 'inserted_at'],
            'rows': [
              ['req-1', 'user-1', 'user-2', 'pending', '2026-09-15T12:00:00Z']
            ]
          }), 200);
        }

        return http.Response(jsonEncode({'success': true}), 200);
      });

      apiService = Get.put(ApiService());
      apiService.client = mockClient;
    });

    test('User Settings uses /api/v1/settings/:user_id REST endpoints', () async {
      final settings = await apiService.getUserSettings('user-123');
      expect(settings, isNotNull);
      expect(settings?['theme'], 'dark');
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/settings/user-123');

      final updateOk = await apiService.updateUserSettings('user-123', {'theme': 'light'});
      expect(updateOk, true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/settings/user-123');
      expect(jsonDecode(recordedRequests.last.body)['theme'], 'light');
    });

    test('Connections uses /api/v1/settings/connections/... REST endpoints', () async {
      final conn = await apiService.getConnection('u1', 'user', 'u2');
      expect(conn?['nickname'], 'Mitra');
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/settings/connections/u1/user/u2');

      final updateOk = await apiService.updateConnection('u1', 'user', 'u2', {'nickname': 'Best Friend'});
      expect(updateOk, true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/settings/connections/u1/user/u2');
    });

    test('Custom Lists and Members use dedicated list REST endpoints', () async {
      final lists = await apiService.getCustomLists('u1');
      expect(lists.length, 1);
      expect(recordedRequests.last.url.path, '/api/v1/settings/lists/u1');

      final created = await apiService.createCustomList('u1', 'Favorites', color: '#ff0000');
      expect(created?['name'], 'Favorites');
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/settings/lists/u1');

      final delOk = await apiService.deleteCustomList('list-1');
      expect(delOk, true);
      expect(recordedRequests.last.method, 'DELETE');
      expect(recordedRequests.last.url.path, '/api/v1/settings/list/list-1');

      final members = await apiService.getListMembers('list-1');
      expect(members.length, 1);
      expect(recordedRequests.last.url.path, '/api/v1/settings/list/list-1/members');

      final addOk = await apiService.addListMember('list-1', 'temple', 'temple-1');
      expect(addOk, true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/settings/list/list-1/members');

      final remOk = await apiService.removeListMember('list-1', 'temple-1');
      expect(remOk, true);
      expect(recordedRequests.last.method, 'DELETE');
      expect(recordedRequests.last.url.path, '/api/v1/settings/list/list-1/members/temple-1');
    });

    test('Call logs use /api/v1/call-logs REST endpoints', () async {
      final logs = await apiService.getCallLogs('user-1');
      expect(logs.length, 1);
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/call-logs/user-1');

      final logOk = await apiService.createCallLog({
        'caller_id': 'user-1',
        'callee_id': 'user-2',
        'call_type': 'video',
      });
      expect(logOk, true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/call-logs');
    });

    test('UGC Moderation & Blocking use /api/v1/blocks and /api/v1/reports', () async {
      final blockOk = await apiService.blockEntity('u1', 'user', 'bad-user', reason: 'harassment');
      expect(blockOk, true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/blocks');

      final unblockOk = await apiService.unblockEntity('u1', 'user', 'bad-user');
      expect(unblockOk, true);
      expect(recordedRequests.last.method, 'DELETE');
      expect(recordedRequests.last.url.path, '/api/v1/blocks');

      final muteOk = await apiService.muteEntity('u1', 'user', 'muted-user');
      expect(muteOk, true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/blocks');

      final isBlockedVal = await apiService.isBlocked('u1', 'user', 'bad-user');
      expect(isBlockedVal, true);

      final isMutedVal = await apiService.isMuted('u1', 'user', 'muted-user');
      expect(isMutedVal, true);

      final repOk = await apiService.reportEntity('u1', 'user', 'bad-user', reason: 'inappropriate', description: 'desc');
      expect(repOk, true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/reports');
    });

    test('Follows use /api/v1/crud/follows REST endpoints', () async {
      final followOk = await apiService.followEntity('u1', 'temple', 't1');
      expect(followOk['success'], true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/crud/follows');

      await apiService.unfollowEntity('u1', 'temple', 't1');
      expect(recordedRequests.last.method, 'DELETE');
      expect(recordedRequests.last.url.path, '/api/v1/crud/follows');
      expect(recordedRequests.last.url.queryParameters['user_id'], 'u1');

      final isFollowingVal = await apiService.isFollowing('u1', 'temple', 't1');
      expect(isFollowingVal, true);
      expect(recordedRequests.last.url.path, '/api/v1/crud/follows/count');

      final followed = await apiService.getFollowedEntities('u1');
      expect(followed.length, 2);
      expect(recordedRequests.last.url.path, '/api/v1/crud/follows');

      final count = await apiService.getFollowerCount('temple', 't1');
      expect(count, 5);
      expect(recordedRequests.last.url.path, '/api/v1/crud/follows/count');
    });

    test('User & Org directory use /api/v1/crud/dharma_users and /api/v1/crud/institutions', () async {
      final users = await apiService.getAllUsers('1');
      expect(users.length, 1);
      expect(users.first['entity_id'], '2');
      expect(recordedRequests.last.url.path, '/api/v1/crud/dharma_users');

      final orgs = await apiService.getAllOrganizations();
      expect(orgs.length, 1);
      expect(orgs.first['name'], 'Kashi Vishwanath');
      expect(recordedRequests.last.url.path, '/api/v1/crud/institutions');

      final recOrgs = await apiService.getRecommendedOrganizations(5, 0);
      expect(recOrgs.length, 1);
      expect(recordedRequests.last.url.path, '/api/v1/crud/institutions');
      expect(recordedRequests.last.url.queryParameters['limit'], '5');
    });
  });

  group('DatabaseService CRUD and SQL Translation Tests', () {
    late DatabaseService dbService;
    late List<http.Request> recordedRequests;

    setUp(() {
      Get.reset();
      recordedRequests = [];

      final mockClient = MockClient((request) async {
        recordedRequests.add(request);

        final path = request.url.path;

        if (path.endsWith('/count')) {
          return http.Response(jsonEncode({'count': 42}), 200);
        }

        if (path.startsWith('/api/v1/crud/')) {
          if (request.method == 'POST' || request.method == 'PUT') {
            return http.Response(jsonEncode({
              'columns': ['id', 'title'],
              'rows': [
                ['1', 'Created Item']
              ]
            }), 200);
          }
          if (request.method == 'DELETE') {
            return http.Response(jsonEncode({'success': true, 'deleted_count': 1}), 200);
          }
          return http.Response(jsonEncode({
            'columns': ['id', 'name', 'user_id'],
            'rows': [
              ['comm-1', 'Vedic Sangha', 10],
              ['comm-2', 'Gita Study', 20]
            ]
          }), 200);
        }

        return http.Response(jsonEncode({'columns': [], 'rows': []}), 200);
      });

      dbService = Get.put(DatabaseService());
      dbService.client = mockClient;
    });

    test('crudGet and crudCount send requests to /api/v1/crud/:table', () async {
      final res = await dbService.crudGet('communities', queryParams: {'user_id': 10}, limit: 5);
      expect(res.length, 2);
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/crud/communities');
      expect(recordedRequests.last.url.queryParameters['user_id'], '10');
      expect(recordedRequests.last.url.queryParameters['limit'], '5');

      final count = await dbService.crudCount('communities');
      expect(count, 42);
      expect(recordedRequests.last.url.path, '/api/v1/crud/communities/count');
    });

    test('query with SQL SELECT routes to /api/v1/crud/:table', () async {
      final res = await dbService.query(
        'SELECT * FROM communities WHERE user_id = @uid LIMIT 10',
        substitutionValues: {'uid': 10},
      );
      expect(res.isNotEmpty, true);
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/crud/communities');
      expect(recordedRequests.last.url.queryParameters['user_id'], '10');
      expect(recordedRequests.last.url.queryParameters['limit'], '10');
    });

    test('queryIndexed with SQL SELECT routes to /api/v1/crud/:table', () async {
      final res = await dbService.queryIndexed(
        'SELECT * FROM communities WHERE id = \$1',
        parameters: ['comm-1'],
      );
      expect(res.first.toColumnMap()['id'], 'comm-1');
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/crud/communities');
      expect(recordedRequests.last.url.queryParameters['id'], 'comm-1');
    });

    test('query with SQL COUNT routes to /api/v1/crud/:table/count', () async {
      final res = await dbService.query(
        'SELECT COUNT(*) as count FROM follows WHERE user_id = @uid',
        substitutionValues: {'uid': 10},
      );
      expect(res.first.toColumnMap()['count'], 42);
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/crud/follows/count');
      expect(recordedRequests.last.url.queryParameters['user_id'], '10');
    });

    test('query with SQL INSERT routes to POST /api/v1/crud/:table', () async {
      final res = await dbService.query(
        'INSERT INTO dharma_passport_entries (title, user_id) VALUES (@title, @uid)',
        substitutionValues: {'title': 'Visited Temple', 'uid': 10},
      );
      expect(res.isNotEmpty, true);
      expect(recordedRequests.last.method, 'POST');
      expect(recordedRequests.last.url.path, '/api/v1/crud/dharma_passport_entries');
      final body = jsonDecode(recordedRequests.last.body);
      expect(body['title'], 'Visited Temple');
      expect(body['user_id'], 10);
    });

    test('query with SQL DELETE routes to DELETE /api/v1/crud/:table', () async {
      await dbService.query(
        'DELETE FROM follows WHERE user_id = @uid',
        substitutionValues: {'uid': 10},
      );
      expect(recordedRequests.last.method, 'DELETE');
      expect(recordedRequests.last.url.path, '/api/v1/crud/follows');
      expect(recordedRequests.last.url.queryParameters['user_id'], '10');
    });

    test('query with SQL UPDATE routes to PUT /api/v1/crud/:table/:id', () async {
      await dbService.query(
        'UPDATE dharma_users SET role = @role WHERE id = @id',
        substitutionValues: {'role': 'ADMIN', 'id': 'u100'},
      );
      expect(recordedRequests.last.method, 'PUT');
      expect(recordedRequests.last.url.path, '/api/v1/crud/dharma_users/u100');
      final body = jsonDecode(recordedRequests.last.body);
      expect(body['role'], 'ADMIN');
    });

    test('query with LOWER() and table aliases in WHERE extracts filters cleanly', () async {
      await dbService.query(
        'SELECT * FROM dharma_users du WHERE LOWER(du.email) = LOWER(@email)',
        substitutionValues: {'email': 'USER@EXAMPLE.COM'},
      );
      expect(recordedRequests.last.method, 'GET');
      expect(recordedRequests.last.url.path, '/api/v1/crud/dharma_users');
      expect(recordedRequests.last.url.queryParameters['email'], 'user@example.com');
    });

    test('DbRow supports both int index and column name index', () async {
      final res = await dbService.query(
        'SELECT id, name FROM communities WHERE id = @id',
        substitutionValues: {'id': 'comm-1'},
      );
      expect(res.isNotEmpty, true);
      final row = res.first;
      expect(row[0], 'comm-1');
      expect(row['id'], 'comm-1');
      expect(row['name'], 'Vedic Sangha');
      expect(row.toColumnMap()['name'], 'Vedic Sangha');
    });
  });
}
