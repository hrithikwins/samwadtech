import '../services/database_service.dart';

class VolunteerRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getOpportunitiesByOrg(String orgId) async {
    try {
      final result = await _db.crudGet(
        'volunteer_tasks',
        queryParams: {
          'organization_id': orgId,
          'status': 'Open',
        },
        limit: 20,
      );

      if (result.isEmpty) return [];

      final list = result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': (col['id'] ?? row[0]).toString(),
                'title': (col['task_name'] ?? row[1]).toString(),
                'description': (col['description'] ?? row[2]).toString(),
                'karma': int.tryParse((col['credits_karma'] ?? row[3]).toString()) ?? 0,
                'status': (col['status'] ?? row[4]).toString(),
              };
            },
          )
          .toList();

      list.sort((a, b) => (b['karma'] as int).compareTo(a['karma'] as int));
      return list;
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    try {
      final result = await _db.crudGet(
        'volunteer_tasks',
        limit: 20,
      );

      if (result.isEmpty) {
        return [];
      }

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': (col['id'] ?? row[0]).toString(),
                'title': (col['task_name'] ?? row[1]).toString(),
                'description': (col['description'] ?? row[2]).toString(),
                'karma': int.tryParse((col['credits_karma'] ?? row[3]).toString()) ?? 0,
                'status': (col['status'] ?? row[4]).toString(),
                'date': (col['created_at'] ?? row[5]).toString().split(' ')[0],
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
