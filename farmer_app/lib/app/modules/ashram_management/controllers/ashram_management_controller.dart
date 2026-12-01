import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../data/services/database_service.dart';
import 'package:get_storage/get_storage.dart';

class AshramManagementController extends GetxController {
  final DatabaseService _db = DatabaseService.to;

  final RxList<Map<String, dynamic>> roomInventory = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> upcomingRetreats = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  String _getUserId() {
    try {
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
    } catch (_) {}
    return '1';
  }

  Future<void> _ensureTables() async {}

  Future<void> _seedData(int userId) async {
    try {
      final count = await _db.crudCount('ashram_rooms', queryParams: {'user_id': userId.toString()});
      if (count > 0) return;

      await _db.crudCreate('ashram_rooms', {'user_id': userId, 'room_type': 'Sadhana Room', 'available': 12, 'total': 20, 'status': 'Occupied (80%)'});
      await _db.crudCreate('ashram_rooms', {'user_id': userId, 'room_type': 'Dormitory', 'available': 45, 'total': 100, 'status': 'Available'});
      await _db.crudCreate('ashram_rooms', {'user_id': userId, 'room_type': 'Premium Suite', 'available': 2, 'total': 10, 'status': 'Limited'});

      await _db.crudCreate('ashram_retreats', {'user_id': userId, 'name': 'Deep Silence Retreat', 'date_range': 'Oct 15 - Oct 20', 'capacity': '45/50'});
      await _db.crudCreate('ashram_retreats', {'user_id': userId, 'name': 'Vedic Wisdom Intensive', 'date_range': 'Nov 02 - Nov 10', 'capacity': '12/30'});
    } catch (e) {
      debugPrint('Ashram seed error: $e');
    }
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    try {
      final userId = int.tryParse(_getUserId()) ?? 1;
      await _ensureTables();
      await _seedData(userId);

      final roomRes = await _db.crudGet(
        'ashram_rooms',
        queryParams: {'user_id': userId.toString()},
      );
      roomInventory.value = roomRes.map((r) {
        final col = r.toColumnMap();
        return {
          'type': col['room_type']?.toString() ?? '',
          'available': col['available'] as int? ?? 0,
          'total': col['total'] as int? ?? 0,
          'status': col['status']?.toString() ?? '',
        };
      }).toList();

      final retreatRes = await _db.crudGet(
        'ashram_retreats',
        queryParams: {'user_id': userId.toString()},
      );
      upcomingRetreats.value = retreatRes.map((r) {
        final col = r.toColumnMap();
        return {
          'name': col['name']?.toString() ?? '',
          'date': col['date_range']?.toString() ?? '',
          'capacity': col['capacity']?.toString() ?? '',
        };
      }).toList();
    } catch (e) {
      debugPrint('Ashram fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
