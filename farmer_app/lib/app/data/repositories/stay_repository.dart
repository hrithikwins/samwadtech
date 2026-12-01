import '../services/database_service.dart';

class StayRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getStays() async {
    try {
      final result = await _db.crudGet('societal_hub_catalog', queryParams: {
        'item_category': 'STAY',
        'limit': '20',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': col['id']?.toString() ?? '',
                'name': col['item_name']?.toString() ?? '',
                'description': col['description']?.toString() ?? '',
                'price': double.tryParse(col['base_price']?.toString() ?? '0') ?? 0.0,
                'imageUrl': col['image_url']?.toString() ?? '',
                'isVerified': true,
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
