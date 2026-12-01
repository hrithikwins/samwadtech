import '../services/database_service.dart';

class CommerceRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getProducts() async {
    try {
      final result = await _db.crudGet('societal_hub_catalog', queryParams: {
        'limit': '50',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': col['id']?.toString() ?? '',
                'name': col['item_name']?.toString() ?? '',
                'category': col['item_category']?.toString() ?? '',
                'description': col['description']?.toString() ?? '',
                'price': double.tryParse(col['base_price']?.toString() ?? '0') ?? 0.0,
                'provider_id': col['provider_id']?.toString(),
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
