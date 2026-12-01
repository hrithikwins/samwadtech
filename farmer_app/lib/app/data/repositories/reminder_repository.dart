import '../services/database_service.dart';

class ReminderRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getUserReminders(String userId) async {
    try {
      final result = await _db.crudGet('user_ritual_reminders', queryParams: {
        'user_id': userId,
        'order_by': 'tithi_date',
        'order': 'asc',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              final dateStr = col['tithi_date']?.toString() ?? '';
              return {
                'id': col['id']?.toString() ?? '',
                'name': col['ritual_name']?.toString() ?? '',
                'date': dateStr.contains(' ') ? dateStr.split(' ')[0] : dateStr,
                'desc': col['description']?.toString() ?? '',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
