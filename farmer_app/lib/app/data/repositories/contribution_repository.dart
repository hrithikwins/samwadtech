import '../services/database_service.dart';

class ContributionRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getOrgContributions(String orgId) async {
    try {
      final assets = await _db.crudGet('media_assets', queryParams: {'limit': '10'});
      return assets.map((a) {
        final col = a.toColumnMap();
        return {
          'type': col['entity_type']?.toString() ?? 'PHOTO',
          'url': col['storage_url']?.toString() ?? '',
          'contributor': 'Devotee',
          'title': col['description']?.toString() ?? 'Sacred Contribution',
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
