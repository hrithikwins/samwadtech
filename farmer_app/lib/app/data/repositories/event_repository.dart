import '../services/database_service.dart';

class EventRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, String>>> getUpcomingFestivals() async {
    try {
      final result = await _db.crudGet(
        'temple_festivals',
        queryParams: {'limit': '50'},
      );

      final festivals = <String>{};
      for (final row in result) {
        final col = row.toColumnMap();
        final name = col['festival_name']?.toString();
        if (name != null && name.trim().isNotEmpty) {
          festivals.add(name.trim());
          if (festivals.length >= 10) break;
        }
      }

      if (festivals.isEmpty) {
        return [];
      }

      return festivals
          .map((name) => {'name': name, 'date': 'Upcoming in 2025'})
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getEventsByOrg(String orgId) async {
    try {
      final result = await _db.crudGet(
        'events',
        queryParams: {
          'organization_id': orgId,
          'order_by': 'start_time',
          'order': 'desc',
          'limit': '20',
        },
      );

      if (result.isEmpty) return [];

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              final startTime = col['start_time']?.toString() ?? '';
              return {
                'id': col['id']?.toString() ?? '',
                'title': col['title']?.toString() ?? '',
                'date': startTime.split(' ').first,
                'type': col['category_id']?.toString() ?? 'EVENT',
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
