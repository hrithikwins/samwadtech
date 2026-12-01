import '../services/database_service.dart';

class SatsangRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getSatsangs() async {
    try {
      final result = await _db.crudGet('satsang_discourses', queryParams: {
        'order_by': 'scheduled_at',
        'order': 'desc',
        'limit': '20',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              final schedStr = col['scheduled_at']?.toString() ?? '';
              final parts = schedStr.split(' ');
              final date = parts.isNotEmpty ? parts[0] : '';
              final time = parts.length > 1 && parts[1].length >= 5 ? parts[1].substring(0, 5) : '';
              return {
                'id': col['id']?.toString() ?? '',
                'title': col['title']?.toString() ?? '',
                'speaker': col['speaker_name']?.toString() ?? '',
                'date': date,
                'time': time,
                'description': col['description']?.toString() ?? '',
                'status': col['status']?.toString() ?? '',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
