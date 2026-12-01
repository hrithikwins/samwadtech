import '../services/database_service.dart';

class OrderRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getOrders(String userId) async {
    try {
      final result = await _db.crudGet('orders', queryParams: {
        'user_id': userId,
        'order_by': 'last_update',
        'order': 'desc',
        'limit': '20',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              final dateStr = col['last_update']?.toString() ?? '';
              return {
                'id': col['id']?.toString() ?? '',
                'name': col['item_name']?.toString() ?? '',
                'price': double.tryParse(col['price']?.toString() ?? '0') ?? 0.0,
                'status': col['status']?.toString() ?? '',
                'date': dateStr.contains(' ') ? dateStr.split(' ')[0] : dateStr,
                'trackingId': col['tracking_id']?.toString() ?? 'N/A',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
