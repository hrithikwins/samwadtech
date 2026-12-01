import '../services/database_service.dart';

class TravelRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getYatras() async {
    try {
      final result = await _db.crudGet('travel_yatra_packages', queryParams: {
        'order_by': 'created_at',
        'order': 'desc',
        'limit': '20',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': col['id']?.toString() ?? '',
                'title': col['title']?.toString() ?? '',
                'description': col['description']?.toString() ?? '',
                'duration': int.tryParse(col['duration_days']?.toString() ?? '1') ?? 1,
                'price': double.tryParse(col['price_base']?.toString() ?? '0') ?? 0.0,
                'startCity': col['start_city']?.toString() ?? '',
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
