import '../services/database_service.dart';

class ChronicleRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getSuccessStories() async {
    try {
      final result = await _db.crudGet('collective_memory', queryParams: {
        'limit': '10',
      });

      return result
          .where((row) => row.toColumnMap()['summary_text'] != null)
          .map(
            (row) {
              final col = row.toColumnMap();
              final memories = col['festival_memories'];
              String title = 'Sacred Union';
              if (memories is List && memories.isNotEmpty) {
                title = memories[0].toString();
              }
              return {
                'id': col['id']?.toString() ?? '',
                'title': title,
                'summary': col['summary_text']?.toString() ?? '',
                'user': col['user_id']?.toString() ?? '',
                'imageUrl': col['image_url']?.toString() ?? '',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
