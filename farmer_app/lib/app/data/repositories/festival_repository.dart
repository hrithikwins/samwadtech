import '../services/database_service.dart';

class FestivalRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getFestivalOverrides(String templeUid) async {
    try {
      final result = await _db.crudGet('temple_festivals', queryParams: {
        'temple_uid': templeUid,
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'name': col['festival_name']?.toString() ?? '',
                'rituals': col['override_rituals'],
                'start': col['start_date']?.toString() ?? '',
                'end': col['end_date']?.toString() ?? '',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
