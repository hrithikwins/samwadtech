import '../services/database_service.dart';

class GlobalTempleRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getGlobalTemples() async {
    try {
      final coreResult = await _db.crudGet('temple_core', limit: 20);
      final mediaResult = await _db.crudGet('media_assets', limit: 50);

      final Map<String, String> mediaMap = {};
      for (final m in mediaResult) {
        final map = m.toColumnMap();
        final uid = map['temple_uid']?.toString() ?? '';
        final url = map['storage_url']?.toString();
        if (uid.isNotEmpty && url != null) {
          mediaMap[uid] = url;
        }
      }

      final filtered = coreResult.where((r) {
        final state = r.toColumnMap()['state']?.toString().toLowerCase() ?? '';
        return state == 'bali' || state == 'cambodia' || state == 'nepal';
      }).toList();

      if (filtered.isEmpty) {
        return [];
      }

      return filtered.map((row) {
        final map = row.toColumnMap();
        final uid = map['temple_uid']?.toString() ?? '';
        final state = map['state']?.toString() ?? 'Bali';
        return {
          'uid': uid,
          'name': map['canonical_name']?.toString() ?? 'Temple',
          'country': state,
          'region': map['district']?.toString() ?? '',
          'imageUrl': mediaMap[uid] ?? '',
          'currency': _getCurrency(state),
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  String _getCurrency(String country) {
    switch (country.toLowerCase()) {
      case 'bali': return 'IDR';
      case 'cambodia': return 'KHR';
      case 'nepal': return 'NPR';
      default: return 'INR';
    }
  }
}
