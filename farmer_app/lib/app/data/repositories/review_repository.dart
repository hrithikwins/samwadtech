import '../services/database_service.dart';

class ReviewRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getPendingReviews() async {
    try {
      final reviews = await _db.crudGet(
        'temple_peer_reviews',
        queryParams: {'status': 'PENDING'},
        limit: 20,
      );

      final users = await _db.crudGet('dharma_users', limit: 50);
      final Map<String, String> userMap = {};
      for (final u in users) {
        final m = u.toColumnMap();
        final id = m['id']?.toString() ?? '';
        final email = m['email']?.toString() ?? 'Scholar';
        if (id.isNotEmpty) userMap[id] = email;
      }

      if (reviews.isEmpty) {
        return [];
      }

      return reviews.map((row) {
        final m = row.toColumnMap();
        final submitterId = m['submitting_user_id']?.toString() ?? '';
        final email = userMap[submitterId] ?? 'Scholar';
        return {
          'id': m['id']?.toString() ?? '',
          'temple': m['temple_uid']?.toString() ?? '',
          'field': m['target_field']?.toString() ?? '',
          'value': m['proposed_value']?.toString() ?? '',
          'user': email.split('@')[0],
          'status': m['status']?.toString() ?? 'PENDING',
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> voteReview(String reviewId, String direction) async {
    await _db.crudCreate('temple_peer_review_votes', {
      'review_id': reviewId,
      'vote_direction': direction,
    });
  }
}
