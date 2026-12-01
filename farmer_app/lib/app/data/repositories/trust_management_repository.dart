import '../services/database_service.dart';

class TrustManagementRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getManagedAssets(String trustId) async {
    try {
      final assets = await _db.crudGet(
        'economics_assets',
        queryParams: {'trust_id': trustId},
        limit: 10,
      );

      final temples = await _db.crudGet('temple_core', limit: 50);
      final Map<String, String> templeMap = {};
      for (final t in temples) {
        final m = t.toColumnMap();
        final uid = m['temple_uid']?.toString() ?? '';
        final name = m['canonical_name']?.toString() ?? 'Temple';
        if (uid.isNotEmpty) templeMap[uid] = name;
      }

      if (assets.isEmpty) {
        return [];
      }

      return assets.map((row) {
        final m = row.toColumnMap();
        final uid = m['temple_uid']?.toString() ?? '';
        return {
          'uid': uid,
          'temple': templeMap[uid] ?? 'Temple',
          'type': m['asset_type']?.toString() ?? 'LAND',
          'value': m['valuation']?.toString() ?? '',
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> updateStaffRole(String userId, String newRole) async {
    await _db.crudUpdate('institution_members', userId, {'role_in_org': newRole});
  }
}
