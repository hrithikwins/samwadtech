import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'secure_config.dart';
import 'realtime_communication_service.dart';
import '../../core/constants/dharma_roles.dart';

class ApiService extends GetxService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static ApiService get to => Get.find();

  Future<ApiService> init() async {
    return this;
  }

  final String baseUrl = SecureConfig.getRequired('API_BASE_URL');
  http.Client client = http.Client();

  dynamic _resolveUserId(dynamic val) {
    return val;
  }

  Future<Map<String, dynamic>> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParams,
  }) async {
    final resolvedBody = body?.map((k, v) => MapEntry(k, _resolveUserId(v)));
    final resolvedQueryParams = queryParams?.map((k, v) => MapEntry(k, _resolveUserId(v)));

    var uri = Uri.parse('$baseUrl$endpoint');
    if (resolvedQueryParams != null && resolvedQueryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: resolvedQueryParams.map((k, v) => MapEntry(k, v.toString())));
    }

    final request = http.Request(method, uri)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json'
      ..headers['x-client'] = 'dharma-kendra-mobile';

    if (resolvedBody != null) {
      request.body = jsonEncode(resolvedBody);
    }

    final response = await client.send(request).timeout(const Duration(seconds: 10));
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (responseBody.isEmpty) return {'success': true};
      return jsonDecode(responseBody);
    } else {
      throw Exception('HTTP ${response.statusCode}: $responseBody');
    }
  }

  List<Map<String, dynamic>> _mapCrudRows(Map<String, dynamic> res) {
    if (res['data'] is List) {
      return (res['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    final columns = (res['columns'] as List?)?.cast<String>() ?? [];
    final rows = res['rows'] as List? ?? [];
    return rows.map((row) => Map<String, dynamic>.fromIterables(columns, row as List)).toList();
  }

  // ── Follows API ────────────────────────────────────────

  Future<Map<String, dynamic>> followEntity(String userId, String entityType, String entityId) async {
    final res = await _makeRequest('POST', '/api/v1/crud/follows', body: {
      'user_id': userId,
      'entity_type': entityType,
      'entity_id': entityId,
    });
    return {'success': true, ...res};
  }

  Future<void> unfollowEntity(String userId, String entityType, String entityId) async {
    await _makeRequest(
      'DELETE',
      '/api/v1/crud/follows',
      queryParams: {
        'user_id': userId,
        'entity_type': entityType,
        'entity_id': entityId,
      },
    );
  }

  Future<bool> isFollowing(String userId, String entityType, String entityId) async {
    try {
      final res = await _makeRequest(
        'GET',
        '/api/v1/crud/follows/count',
        queryParams: {
          'user_id': userId,
          'entity_type': entityType,
          'entity_id': entityId,
        },
      );
      final count = res['count'] as int? ?? 0;
      return count > 0;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getFollowedEntities(String userId) async {
    try {
      final res = await _makeRequest(
        'GET',
        '/api/v1/crud/follows',
        queryParams: {'user_id': userId},
      );
      return _mapCrudRows(res);
    } catch (_) {
      return [];
    }
  }

  Future<int> getFollowerCount(String entityType, String entityId) async {
    try {
      final res = await _makeRequest(
        'GET',
        '/api/v1/crud/follows/count',
        queryParams: {
          'entity_type': entityType,
          'entity_id': entityId,
        },
      );
      return res['count'] as int? ?? 0;
    } catch (_) {
      return 0;
    }
  }

  // ── Sangha API ─────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getSanghaFeed(String userId) async {
    try {
      final res = await _makeRequest('GET', '/api/sangha/feed/$userId');
      if (res['data'] is List) {
        return (res['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } catch (_) {
      try {
        return await getFollowedEntities(userId);
      } catch (_) {
        return [];
      }
    }
  }

  // ── Messages API ───────────────────────────────────────

  Future<Map<String, dynamic>> createMessage(Map<String, dynamic> messageData) async {
    try {
      return await _makeRequest('POST', '/api/v1/support/messages', body: messageData);
    } catch (_) {
      final res = await _makeRequest('POST', '/api/v1/crud/support_messages', body: messageData);
      return {'success': true, ...res};
    }
  }

  // ── User Settings ──────────────────────────────────────

  Future<Map<String, dynamic>?> getUserSettings(String userId) async {
    try {
      final res = await _makeRequest('GET', '/api/v1/settings/$userId');
      if (res['data'] is Map<String, dynamic>) {
        return res['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateUserSettings(String userId, Map<String, dynamic> settings) async {
    try {
      await _makeRequest('POST', '/api/v1/settings/$userId', body: settings);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Connections ────────────────────────────────────────

  Future<Map<String, dynamic>?> getConnection(String userId, String entityType, String entityId) async {
    try {
      final res = await _makeRequest('GET', '/api/v1/settings/connections/$userId/$entityType/$entityId');
      if (res['data'] is Map<String, dynamic>) {
        return res['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updateConnection(String userId, String entityType, String entityId, Map<String, dynamic> data) async {
    try {
      await _makeRequest('POST', '/api/v1/settings/connections/$userId/$entityType/$entityId', body: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Custom Lists ───────────────────────────────────────

  Future<List<Map<String, dynamic>>> getCustomLists(String userId) async {
    try {
      final res = await _makeRequest('GET', '/api/v1/settings/lists/$userId');
      if (res['data'] is List) {
        return (res['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createCustomList(String userId, String name, {String color = '#525266'}) async {
    try {
      final res = await _makeRequest('POST', '/api/v1/settings/lists/$userId', body: {
        'name': name,
        'color': color,
      });
      if (res['data'] is Map<String, dynamic>) {
        return res['data'] as Map<String, dynamic>;
      }
      return res;
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteCustomList(String listId) async {
    try {
      await _makeRequest('DELETE', '/api/v1/settings/list/$listId');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getListMembers(String listId) async {
    try {
      final res = await _makeRequest('GET', '/api/v1/settings/list/$listId/members');
      if (res['data'] is List) {
        return (res['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> addListMember(String listId, String entityType, String entityId) async {
    try {
      await _makeRequest('POST', '/api/v1/settings/list/$listId/members', body: {
        'entity_type': entityType,
        'entity_id': entityId,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> removeListMember(String listId, String entityId) async {
    try {
      await _makeRequest('DELETE', '/api/v1/settings/list/$listId/members/$entityId');
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Call Logs ──────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getCallLogs(String userId) async {
    try {
      final res = await _makeRequest('GET', '/api/v1/call-logs/$userId');
      if (res['data'] is List) {
        return (res['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> createCallLog(Map<String, dynamic> callData) async {
    try {
      await _makeRequest('POST', '/api/v1/call-logs', body: callData);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Connection Requests ──────────────────────────────────

  Future<bool> checkUserExists(String userId) async {
    final resolvedUserId = _resolveUserId(userId).toString();
    try {
      final res = await _makeRequest('GET', '/api/v1/crud/dharma_users/count', queryParams: {'id': resolvedUserId});
      final count = res['count'] as int? ?? 0;
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> sendConnectionRequest(String requesterUserId, String targetUserId) async {
    final resolvedRequester = _resolveUserId(requesterUserId).toString();
    final resolvedTarget = _resolveUserId(targetUserId).toString();
    try {
      final wsResult = await Get.find<RealtimeCommunicationService>().pushRequest('learning:lobby', 'send_connection_request', {
        'requester_user_id': resolvedRequester,
        'target_user_id': resolvedTarget,
      });
      return wsResult;
    } catch (_) {
      return await _makeRequest('POST', '/api/connection-requests', body: {
        'requester_user_id': resolvedRequester,
        'target_user_id': resolvedTarget,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getConnectionRequests(String userId) async {
    try {
      final reqAsRequester = await _makeRequest('GET', '/api/v1/crud/dharma_connection_requests', queryParams: {
        'requester_user_id': userId,
      });
      final reqAsTarget = await _makeRequest('GET', '/api/v1/crud/dharma_connection_requests', queryParams: {
        'target_user_id': userId,
      });

      final rows1 = _mapCrudRows(reqAsRequester);
      final rows2 = _mapCrudRows(reqAsTarget);

      final Map<String, Map<String, dynamic>> deduped = {};
      for (final r in [...rows1, ...rows2]) {
        final id = r['id']?.toString() ?? '';
        if (id.isNotEmpty) {
          deduped[id] = r;
        }
      }

      final list = deduped.values.toList();
      list.sort((a, b) {
        final aTime = a['inserted_at']?.toString() ?? '';
        final bTime = b['inserted_at']?.toString() ?? '';
        return bTime.compareTo(aTime);
      });
      return list;
    } catch (_) {
      return [];
    }
  }

  // ── Block / Mute / Report ───────────────────────────────

  Future<bool> blockEntity(String userId, String entityType, String entityId, {String reason = ''}) async {
    try {
      await _makeRequest('POST', '/api/v1/blocks', body: {
        'user_id': userId,
        'entity_type': entityType,
        'entity_id': entityId,
        'reason': reason.isEmpty ? 'blocked' : reason,
        'muted': false,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unblockEntity(String userId, String entityType, String entityId) async {
    try {
      await _makeRequest('DELETE', '/api/v1/blocks', queryParams: {
        'user_id': userId,
        'entity_type': entityType,
        'entity_id': entityId,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> muteEntity(String userId, String entityType, String entityId) async {
    try {
      await _makeRequest('POST', '/api/v1/blocks', body: {
        'user_id': userId,
        'entity_type': entityType,
        'entity_id': entityId,
        'muted': true,
        'reason': 'muted',
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unmuteEntity(String userId, String entityType, String entityId) async {
    try {
      await _makeRequest('DELETE', '/api/v1/blocks', queryParams: {
        'user_id': userId,
        'entity_type': entityType,
        'entity_id': entityId,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isBlocked(String userId, String entityType, String entityId) async {
    try {
      final res = await _makeRequest('GET', '/api/v1/blocks/$userId');
      final blocks = (res['data'] as List? ?? []).cast<Map<String, dynamic>>();
      return blocks.any((b) =>
          b['blocked_entity_type']?.toString() == entityType &&
          b['blocked_entity_id']?.toString() == entityId &&
          (b['muted'] == false || b['muted'] == null || b['muted'].toString() == 'false'));
    } catch (_) {
      return false;
    }
  }

  Future<bool> isMuted(String userId, String entityType, String entityId) async {
    try {
      final res = await _makeRequest('GET', '/api/v1/blocks/$userId');
      final blocks = (res['data'] as List? ?? []).cast<Map<String, dynamic>>();
      return blocks.any((b) =>
          b['blocked_entity_type']?.toString() == entityType &&
          b['blocked_entity_id']?.toString() == entityId &&
          (b['muted'] == true || b['muted'].toString() == 'true'));
    } catch (_) {
      return false;
    }
  }

  Future<bool> reportEntity(String userId, String entityType, String entityId, {required String reason, String description = ''}) async {
    try {
      await _makeRequest('POST', '/api/v1/reports', body: {
        'user_id': userId,
        'entity_type': entityType,
        'entity_id': entityId,
        'reason': reason,
        'description': description,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── File Upload ─────────────────────────────────────────

  Future<Map<String, dynamic>> uploadFile(String filePath) async {
    final uri = Uri.parse('$baseUrl/api/v1/upload');
    final request = http.MultipartRequest('POST', uri)
      ..headers['x-client'] = 'dharma-kendra-mobile'
      ..files.add(await http.MultipartFile.fromPath('file', filePath));
    final response = await request.send().timeout(const Duration(minutes: 2));
    final body = await response.stream.bytesToString();
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(body);
    }
    throw Exception('Upload failed: HTTP ${response.statusCode}: $body');
  }

  // ── Directory & Discovery ─────────────────────────────

  Future<List<Map<String, dynamic>>> getAllUsers(String currentUserId) async {
    try {
      final res = await _makeRequest('GET', '/api/v1/crud/dharma_users');
      final users = _mapCrudRows(res);
      final filtered = users.where((u) => u['id']?.toString() != currentUserId).map((u) {
        final role = u['role']?.toString();
        final isConsultant = DharmaRoles.isConsultant(role);
        return {
          'entity_id': u['id']?.toString() ?? '',
          'entity_type': 'user',
          'entity_subtype': isConsultant ? 'consultant' : 'buddy',
          'name': u['name'] ?? '',
          'mode': role ?? 'SEEKER',
          'category': u['category'] ?? 'standard',
          ...u,
        };
      }).toList();
      filtered.sort((a, b) => (a['name']?.toString() ?? '').compareTo(b['name']?.toString() ?? ''));
      return filtered;
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAllOrganizations() async {
    try {
      final res = await _makeRequest('GET', '/api/v1/crud/institutions');
      final institutions = _mapCrudRows(res);
      final mapped = institutions.map((inst) {
        return {
          'entity_id': inst['id']?.toString() ?? '',
          'entity_type': inst['type']?.toString() ?? 'institution',
          'name': inst['name'] ?? '',
          'address': inst['address'] ?? '',
          'description': inst['description'] ?? '',
          'website': inst['website'] ?? '',
          ...inst,
        };
      }).toList();
      mapped.sort((a, b) => (a['name']?.toString() ?? '').compareTo(b['name']?.toString() ?? ''));
      return mapped;
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getRecommendedOrganizations(int limit, int offset) async {
    try {
      final res = await _makeRequest(
        'GET',
        '/api/v1/crud/institutions',
        queryParams: {'limit': limit.toString(), 'offset': offset.toString()},
      );
      final institutions = _mapCrudRows(res);
      return institutions.map((inst) {
        return {
          'entity_id': inst['id']?.toString() ?? '',
          'entity_type': inst['type']?.toString() ?? 'institution',
          'name': inst['name'] ?? '',
          'address': inst['address'] ?? '',
          'description': inst['description'] ?? '',
          'website': inst['website'] ?? '',
          'followers_count': 0,
          ...inst,
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  void dispose() {
    client.close();
  }

  Future<ApiResponse> post(String endpoint, {Map<String, dynamic>? data}) async {
    final res = await _makeRequest('POST', endpoint, body: data);
    return ApiResponse(res);
  }

  Future<ApiResponse> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    final res = await _makeRequest('GET', endpoint, queryParams: queryParams);
    return ApiResponse(res);
  }

  Future<ApiResponse> delete(String endpoint, {Map<String, dynamic>? data}) async {
    final res = await _makeRequest('DELETE', endpoint, body: data);
    return ApiResponse(res);
  }
}

class ApiResponse {
  final Map<String, dynamic> data;
  final int statusCode;
  ApiResponse(this.data, {this.statusCode = 200});

  dynamic operator [](String key) => data[key];
}
