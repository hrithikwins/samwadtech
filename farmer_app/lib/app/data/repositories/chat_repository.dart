import '../services/database_service.dart';

class ChatRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getMessages(String slug) async {
    try {
      final threads = await _db.crudGet(
        'temple_talk_threads',
        queryParams: {'temple_slug': slug},
        limit: 50,
      );

      final users = await _db.crudGet('dharma_users', limit: 100);
      final Map<String, String> userMap = {};
      for (final u in users) {
        final m = u.toColumnMap();
        final id = m['id']?.toString() ?? '';
        final email = m['email']?.toString() ?? m['username']?.toString() ?? 'Devotee';
        if (id.isNotEmpty) userMap[id] = email;
      }

      if (threads.isEmpty) {
        return [];
      }

      return threads.map((row) {
        final map = row.toColumnMap();
        final uid = map['user_id']?.toString() ?? '';
        final email = userMap[uid] ?? 'Seeker';
        final createdAt = map['created_at']?.toString() ?? map['inserted_at']?.toString() ?? '';
        final timeStr = createdAt.contains(' ')
            ? createdAt.split(' ')[1].substring(0, 5)
            : (createdAt.length >= 16 ? createdAt.substring(11, 16) : '10:00');
        return {
          'sender': email.split('@')[0],
          'content': map['content']?.toString() ?? '',
          'time': timeStr,
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> sendMessage(String slug, String userId, String content) async {
    await _db.crudCreate('temple_talk_threads', {
      'temple_slug': slug,
      'user_id': userId,
      'content': content,
    });
  }
}
