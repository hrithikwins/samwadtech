import '../services/database_service.dart';

class SadhanaRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getSadhanaLogs(String userId) async {
    try {
      final result = await _db.crudGet('user_sadhana_logs', queryParams: {
        'user_id': userId,
        'order_by': 'logged_at',
        'order': 'desc',
        'limit': '30',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              final dateStr = col['logged_at']?.toString() ?? '';
              return {
                'id': col['id']?.toString() ?? '',
                'type': col['activity_type']?.toString() ?? '',
                'name': col['activity_name']?.toString() ?? '',
                'count': int.tryParse(col['count_value']?.toString() ?? '0') ?? 0,
                'date': dateStr.contains(' ') ? dateStr.split(' ')[0] : dateStr,
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> logSadhana(String userId, String type, String name, int count) async {
    await _db.crudCreate('user_sadhana_logs', {
      'user_id': userId,
      'activity_type': type,
      'activity_name': name,
      'count_value': count,
    });
  }
}
