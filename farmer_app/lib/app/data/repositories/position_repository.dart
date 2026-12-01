import '../services/database_service.dart';

class PositionRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getNearbyTemples(double lat, double lng) async {
    try {
      final geoResult = await _db.crudGet('geo_sacred_location', limit: 20);
      final coreResult = await _db.crudGet('temple_core', limit: 50);

      final Map<String, String> coreMap = {};
      for (final c in coreResult) {
        final m = c.toColumnMap();
        final uid = m['temple_uid']?.toString() ?? '';
        final name = m['canonical_name']?.toString() ?? 'Temple';
        if (uid.isNotEmpty) coreMap[uid] = name;
      }

      final List<Map<String, dynamic>> temples = [];
      for (final g in geoResult) {
        final m = g.toColumnMap();
        final uid = m['temple_uid']?.toString() ?? '';
        final gLat = (m['latitude'] as num?)?.toDouble();
        final gLng = (m['longitude'] as num?)?.toDouble();
        if (gLat != null && gLng != null) {
          final dist = (gLat - lat) * (gLat - lat) + (gLng - lng) * (gLng - lng);
          temples.add({
            'uid': uid,
            'name': coreMap[uid] ?? 'Temple',
            'city': m['city_town']?.toString() ?? '',
            'distance': dist,
          });
        }
      }

      temples.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));
      return temples.take(10).toList();
    } catch (e) {
      return [];
    }
  }
}
