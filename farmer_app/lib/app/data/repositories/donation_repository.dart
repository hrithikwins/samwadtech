import '../services/database_service.dart';

class DonationRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getDonationNeeds() async {
    try {
      final result = await _db.crudGet('societal_hub_catalog', queryParams: {
        'item_category': 'DONATION',
        'limit': '10',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': col['id']?.toString() ?? '',
                'title': col['item_name']?.toString() ?? '',
                'description': col['description']?.toString() ?? '',
                'target': double.tryParse(col['base_price']?.toString() ?? '0') ?? 0.0,
                'category': col['item_category']?.toString() ?? '',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
