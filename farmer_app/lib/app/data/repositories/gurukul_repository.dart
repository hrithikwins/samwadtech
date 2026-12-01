import '../services/database_service.dart';

class GurukulRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getProgramsByOrg(String orgId) async {
    // Learning Engine integration — query learning_programs or courses
    try {
      final result = await _db.crudGet('learning_programs', queryParams: {
        'organization_id': orgId,
        'limit': '20',
      });

      if (result.isNotEmpty) {
        return result
            .map(
              (row) {
                final col = row.toColumnMap();
                return {
                  'id': col['id']?.toString() ?? '',
                  'title': col['title']?.toString() ?? '',
                  'description': col['description']?.toString() ?? '',
                  'duration': col['duration']?.toString() ?? '',
                  'level': col['level']?.toString() ?? '',
                };
              },
            )
            .toList();
      }
    } catch (_) {
      // Table may not exist yet
    }

    // Fallback: search institutional_governance for gurukul-like entries
    try {
      final result = await _db.crudGet('institutional_governance', queryParams: {
        'id': orgId,
        'limit': '1',
      });

      if (result.isNotEmpty) {
        final col = result.first.toColumnMap();
        return [
          {
            'title': '${col['name']} Programs',
            'description': col['history_summary']?.toString() ?? '',
            'duration': 'Ongoing',
            'level': 'All Levels',
          },
        ];
      }
    } catch (_) {}

    return [];
  }

  Future<List<Map<String, dynamic>>> getGurukuls() async {
    try {
      final result = await _db.crudGet('institutional_governance', queryParams: {
        'limit': '50',
      });

      return result
          .where((row) {
            final col = row.toColumnMap();
            final name = col['name']?.toString().toLowerCase() ?? '';
            return name.contains('gurukul') || name.contains('pathshala');
          })
          .take(20)
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': col['id']?.toString() ?? '',
                'name': col['name']?.toString() ?? '',
                'summary': col['history_summary']?.toString() ?? '',
                'trust': col['trust_name']?.toString() ?? '',
                'contact': col['contact_details']?.toString() ?? '',
                'subjects': ['Veda', 'Vyakarana', 'Jyotisha'],
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
