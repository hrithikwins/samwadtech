import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'secure_config.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../core/theme/app_colors.dart';

class UgcModerationService extends GetxService {
  static UgcModerationService get to => Get.find();

  final _storage = GetStorage();
  final blockedUserIds = <String>{}.obs;

  String get _currentUserId {
    try {
      final auth = Get.find<AuthController>();
      return auth.currentUserId;
    } catch (_) {
      return _storage.read<String>('user_id') ?? 'devotee_user';
    }
  }

  String get _baseUrl {
    try {
      return SecureConfig.apiBaseUrl;
    } catch (_) {
      return 'http://localhost:4000';
    }
  }

  @override
  void onInit() {
    super.onInit();
    _loadCachedBlocks();
    fetchBlockedUsers();
  }

  void _loadCachedBlocks() {
    final List<dynamic>? cached = _storage.read<List<dynamic>>('ugc_blocked_users');
    if (cached != null) {
      blockedUserIds.assignAll(cached.map((e) => e.toString()));
    }
  }

  Future<void> fetchBlockedUsers() async {
    final userId = _currentUserId;
    if (userId.isEmpty || userId == 'devotee_user') return;

    try {
      final uri = Uri.parse('$_baseUrl/api/v1/blocks/$userId');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        if (body['data'] is List) {
          final Set<String> ids = {};
          for (final item in body['data']) {
            final id = item['blocked_entity_id']?.toString();
            if (id != null) ids.add(id);
          }
          blockedUserIds.assignAll(ids);
          _storage.write('ugc_blocked_users', ids.toList());
        }
      }
    } catch (e) {
      debugPrint('Error fetching blocked users: $e');
    }
  }

  bool isBlocked(String? userId) {
    if (userId == null || userId.isEmpty) return false;
    return blockedUserIds.contains(userId);
  }

  Future<bool> blockUser({
    required String blockedUserId,
    String entityType = 'user',
    String reason = 'User Blocked',
  }) async {
    final userId = _currentUserId;
    blockedUserIds.add(blockedUserId);
    _storage.write('ugc_blocked_users', blockedUserIds.toList());

    try {
      final uri = Uri.parse('$_baseUrl/api/v1/blocks');
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'entity_type': entityType,
          'entity_id': blockedUserId,
          'reason': reason,
        }),
      );
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('Block user API error: $e');
      return true; // Keep local block active
    }
  }

  Future<bool> unblockUser({
    required String blockedUserId,
    String entityType = 'user',
  }) async {
    final userId = _currentUserId;
    blockedUserIds.remove(blockedUserId);
    _storage.write('ugc_blocked_users', blockedUserIds.toList());

    try {
      final uri = Uri.parse('$_baseUrl/api/v1/blocks');
      final req = http.Request('DELETE', uri);
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode({
        'user_id': userId,
        'entity_type': entityType,
        'entity_id': blockedUserId,
      });
      final streamed = await req.send();
      return streamed.statusCode == 200;
    } catch (e) {
      debugPrint('Unblock user API error: $e');
      return true;
    }
  }

  Future<bool> reportUser({
    required String reportedUserId,
    String entityType = 'user',
    required String reason,
    String description = '',
  }) async {
    final userId = _currentUserId;
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/reports');
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'entity_type': entityType,
          'entity_id': reportedUserId,
          'reason': reason,
          'description': description,
        }),
      );
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('Report user API error: $e');
      return false;
    }
  }

  void showModerationDialog(
    BuildContext context, {
    required String targetUserId,
    required String targetUserName,
    VoidCallback? onBlocked,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Options for $targetUserName',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined, color: Colors.orange),
                title: const Text('Report User'),
                subtitle: const Text('Report harassment, spam, or inappropriate content'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showReportReasonDialog(context, targetUserId, targetUserName);
                },
              ),
              ListTile(
                leading: const Icon(Icons.block, color: Colors.red),
                title: const Text('Block User'),
                subtitle: const Text('You will not see messages or posts from this user'),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmBlockUser(context, targetUserId, targetUserName, onBlocked);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmBlockUser(
    BuildContext context,
    String targetUserId,
    String targetUserName,
    VoidCallback? onBlocked,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Block $targetUserName?'),
        content: const Text(
          'Blocked users cannot send you messages and their content will be hidden from your community feeds.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await blockUser(blockedUserId: targetUserId);
              if (onBlocked != null) onBlocked();
              Get.snackbar(
                'User Blocked',
                '$targetUserName has been blocked.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.black87,
                colorText: Colors.white,
              );
            },
            child: const Text('Block', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showReportReasonDialog(
    BuildContext context,
    String targetUserId,
    String targetUserName,
  ) {
    final reasons = [
      'Inappropriate / Offensive Content',
      'Harassment or Bullying',
      'Spam or Scam',
      'Impersonation',
      'Other',
    ];

    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Report $targetUserName'),
        children: reasons.map((reason) {
          return SimpleDialogOption(
            onPressed: () async {
              Navigator.pop(ctx);
              await reportUser(reportedUserId: targetUserId, reason: reason);
              Get.snackbar(
                'Report Submitted',
                'Thank you for reporting. Our moderation team will review this within 24 hours.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColors.governmentBlue,
                colorText: Colors.white,
                duration: const Duration(seconds: 4),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(reason),
            ),
          );
        }).toList(),
      ),
    );
  }
}
