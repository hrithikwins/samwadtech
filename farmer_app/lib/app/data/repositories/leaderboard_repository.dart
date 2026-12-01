import '../services/database_service.dart';

class LeaderboardRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getGlobalLeaderboard() async {
    try {
      final leaders = await _db.crudGet(
        'civilizational_leaderboard',
        queryParams: {
          'limit': '10',
          'order_by': 'total_xp',
          'order': 'desc',
        },
      );

      if (leaders.isEmpty) {
        final topUsers = await _db.crudGet('dharma_users', queryParams: {
          'limit': '10',
          'order_by': 'reputation_xp',
          'order': 'desc',
        });
        return topUsers.map((u) {
          final col = u.toColumnMap();
          final name = col['name']?.toString() ?? col['username']?.toString() ?? 'Devotee';
          final xp = int.tryParse(col['reputation_xp']?.toString() ?? '0') ?? 0;
          return {
            'name': name,
            'xp': xp,
            'tier': xp > 5000 ? 'DHARMA_STAMBHA' : 'PILGRIM',
          };
        }).toList();
      }

      final users = await _db.crudGet('dharma_users');
      final userMap = <String, Map<String, dynamic>>{};
      for (final u in users) {
        final col = u.toColumnMap();
        final id = col['id']?.toString();
        if (id != null) userMap[id] = col;
      }

      return leaders.map((row) {
        final col = row.toColumnMap();
        final userId = col['user_id']?.toString() ?? '';
        final user = userMap[userId];
        final name = user?['name']?.toString() ?? user?['username']?.toString() ?? user?['email']?.toString() ?? 'Seeker';
        return {
          'name': name.contains('@') ? name.split('@')[0] : name,
          'xp': int.tryParse(col['total_xp']?.toString() ?? '0') ?? 0,
          'tier': col['rank_tier']?.toString() ?? 'PILGRIM',
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> aggregateXp(String userId) async {
    try {
      final logs = await _db.crudGet('user_sadhana_logs', queryParams: {'user_id': userId});
      int totalXp = 0;
      for (final row in logs) {
        final col = row.toColumnMap();
        totalXp += int.tryParse(col['count_value']?.toString() ?? '0') ?? 0;
      }

      final existing = await _db.crudGet('civilizational_leaderboard', queryParams: {'user_id': userId});
      if (existing.isNotEmpty) {
        final id = existing.first.toColumnMap()['id']?.toString();
        if (id != null) {
          await _db.crudUpdate('civilizational_leaderboard', id, {'total_xp': totalXp});
        }
      }
    } catch (e) {
      // Mock logic
    }
  }
}
