import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../data/services/database_service.dart';
import 'package:get_storage/get_storage.dart';

class TrustManagementController extends GetxController {
  final DatabaseService _db = DatabaseService.to;

  final RxString trustName = ''.obs;
  final RxString trustType = ''.obs;
  final RxList<Map<String, dynamic>> transparencyReports = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> trustees = <Map<String, dynamic>>[].obs;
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
      final count = await _db.crudCount('trusts', queryParams: {'user_id': userId.toString()});
      if (count > 0) return;

      final trustRes = await _db.crudCreate('trusts', {
        'user_id': userId,
        'name': 'Kashi Vishwanath Trust',
        'type': 'Public Charitable Trust',
      });
      final trustId = trustRes.isNotEmpty ? (trustRes.first.toColumnMap()['id'] ?? trustRes.first[0]) : null;
      if (trustId == null) return;

      await _db.crudCreate('trustees', {'trust_id': trustId, 'user_id': userId, 'name': 'Shri Rajesh Kumar', 'role': 'Chairman'});
      await _db.crudCreate('trustees', {'trust_id': trustId, 'user_id': userId, 'name': 'Dr. S. Meenakshi', 'role': 'Secretary'});
      await _db.crudCreate('trustees', {'trust_id': trustId, 'user_id': userId, 'name': 'Shri Amit Sharma', 'role': 'Treasurer'});

      await _db.crudCreate('transparency_reports', {'trust_id': trustId, 'user_id': userId, 'title': 'Annual Financial Audit 2024', 'report_date': 'March 2025', 'status': 'Verified'});
      await _db.crudCreate('transparency_reports', {'trust_id': trustId, 'user_id': userId, 'title': 'Temple Expansion Project Report', 'report_date': 'January 2025', 'status': 'Published'});
    } catch (e) {
      debugPrint('Trust seed error: $e');
    }
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    try {
      final userId = int.tryParse(_getUserId()) ?? 1;
      await _ensureTables();
      await _seedData(userId);

      final trustRes = await _db.crudGet(
        'trusts',
        queryParams: {'user_id': userId.toString()},
        limit: 1,
      );
      if (trustRes.isNotEmpty) {
        final t = trustRes.first.toColumnMap();
        trustName.value = t['name']?.toString() ?? '';
        trustType.value = t['type']?.toString() ?? '';
        final trustId = t['id'];

        if (trustId != null) {
          final trusteeRes = await _db.crudGet(
            'trustees',
            queryParams: {'trust_id': trustId.toString()},
          );
          trustees.value = trusteeRes.map((r) {
            final col = r.toColumnMap();
            return {
              'name': col['name']?.toString() ?? '',
              'role': col['role']?.toString() ?? '',
            };
          }).toList();

          final reportRes = await _db.crudGet(
            'transparency_reports',
            queryParams: {'trust_id': trustId.toString()},
          );
          transparencyReports.value = reportRes.map((r) {
            final col = r.toColumnMap();
            return {
              'title': col['title']?.toString() ?? '',
              'date': col['report_date']?.toString() ?? '',
              'status': col['status']?.toString() ?? '',
            };
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('Trust fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
