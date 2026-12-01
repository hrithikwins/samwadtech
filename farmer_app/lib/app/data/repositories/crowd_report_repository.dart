import '../services/database_service.dart';

class CrowdReportRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<Map<String, dynamic>> getDensity(String templeUid) async {
    try {
      final result = await _db.crudGet(
        'visitor_pilgrimage',
        queryParams: {'temple_uid': templeUid},
        limit: 1,
      );

      if (result.isEmpty) return {'level': 'LOW', 'time': 'Just now'};

      final map = result.first.toColumnMap();
      final reported = map['last_reported_at']?.toString() ?? '';
      final timeStr = reported.contains(' ') ? reported.split(' ')[1].substring(0, 5) : 'Just now';

      return {
        'level': map['density_level']?.toString() ?? 'LOW',
        'time': timeStr,
      };
    } catch (e) {
      return {'level': 'UNKNOWN', 'time': '--'};
    }
  }

  Future<void> reportDensity(String templeUid, String level) async {
    await _db.crudUpdate('visitor_pilgrimage', templeUid, {
      'density_level': level,
      'last_reported_at': DateTime.now().toIso8601String(),
    });
  }
}
