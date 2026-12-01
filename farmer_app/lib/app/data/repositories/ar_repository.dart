import '../services/database_service.dart';

class ARRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getSacredPoints(String slug) async {
    try {
      final coreResult = await _db.crudGet('temple_core', queryParams: {'slug': slug}, limit: 5);
      if (coreResult.isEmpty) {
        return [];
      }

      final List<Map<String, dynamic>> points = [];
      for (final core in coreResult) {
        final cMap = core.toColumnMap();
        final uid = cMap['temple_uid']?.toString() ?? '';
        final geo = await _db.crudGet('geo_sacred_location', queryParams: {'temple_uid': uid});
        if (geo.isNotEmpty) {
          final gMap = geo.first.toColumnMap();
          points.add({
            'name': cMap['canonical_name']?.toString() ?? '',
            'lat': (gMap['latitude'] as num?)?.toDouble() ?? 0.0,
            'lng': (gMap['longitude'] as num?)?.toDouble() ?? 0.0,
            'deity': cMap['deity_supreme']?.toString() ?? cMap['deity']?.toString() ?? 'Deity',
          });
        }
      }
      return points;
    } catch (e) {
      return [];
    }
  }
}
