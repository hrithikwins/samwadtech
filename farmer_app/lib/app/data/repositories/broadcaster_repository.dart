import '../services/database_service.dart';

class BroadcasterRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getBroadcastFeed() async {
    try {
      final result = await _db.crudGet('institutional_broadcaster_feed', queryParams: {
        'order_by': 'published_at',
        'order': 'desc',
        'limit': '20',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': col['id']?.toString() ?? '',
                'orgId': col['org_id']?.toString() ?? '',
                'title': col['title']?.toString() ?? '',
                'content': col['content']?.toString() ?? '',
                'mediaUrls': col['media_urls'],
                'publishedAt': col['published_at']?.toString() ?? '',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
