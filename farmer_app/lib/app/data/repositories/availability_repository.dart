import '../services/database_service.dart';

class AvailabilityRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<Map<String, dynamic>>> getAvailability(String providerId) async {
    try {
      final result = await _db.crudGet('provider_availability', queryParams: {
        'provider_id': providerId,
        'order_by': 'slot_start',
        'order': 'asc',
      });

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'id': col['id']?.toString() ?? '',
                'start': col['slot_start']?.toString() ?? '',
                'end': col['slot_end']?.toString() ?? '',
                'isBooked': col['is_booked'] == true,
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
