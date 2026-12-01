import '../services/database_service.dart';

class ArchiveRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getArchiveItems() async {
    try {
      final mediaAssets = await _db.crudGet(
        'media_assets',
        queryParams: {'media_type': 'archive'},
        limit: 20,
      );

      final temples = await _db.crudGet('temple_core', limit: 50);
      final Map<String, String> templeMap = {};
      for (final t in temples) {
        final m = t.toColumnMap();
        final uid = m['temple_uid']?.toString() ?? '';
        final name = m['canonical_name']?.toString() ?? 'Universal';
        if (uid.isNotEmpty) templeMap[uid] = name;
      }

      if (mediaAssets.isEmpty) {
        return [];
      }

      return mediaAssets.map((row) {
        final m = row.toColumnMap();
        final uid = m['temple_uid']?.toString() ?? '';
        return {
          'id': m['id']?.toString() ?? '',
          'url': m['storage_url']?.toString() ?? '',
          'type': m['entity_type']?.toString() ?? '',
          'temple': templeMap[uid] ?? 'Universal',
          'transcript': m['description']?.toString() ?? 'No transcript available.',
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }
}
