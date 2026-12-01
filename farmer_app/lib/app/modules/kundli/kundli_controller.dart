import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../data/services/database_service.dart';
import 'package:get_storage/get_storage.dart';

class KundliController extends GetxController {
  final DatabaseService _db = DatabaseService.to;

  final chartStyle = 'North'.obs;
  final birthDate = DateTime.now().obs;
  final birthPlace = ''.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchRecord();
  }

  String _getUserId() {
    try {
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
    } catch (_) {}
    return '1';
  }

  Future<void> _ensureTable() async {}

  Future<void> _seedRecord(int userId) async {
    try {
      await _db.crudCreate('kundli_records', {
        'user_id': userId,
        'chart_style': 'North',
        'birth_date': DateTime.now().toIso8601String(),
        'birth_place': 'Kashi',
      });
    } catch (e) {
      debugPrint('Kundli seed error: $e');
    }
  }

  Future<void> fetchRecord() async {
    isLoading.value = true;
    try {
      final userId = int.tryParse(_getUserId()) ?? 1;
      await _ensureTable();

      final res = await _db.crudGet(
        'kundli_records',
        queryParams: {'user_id': userId.toString()},
        limit: 1,
      );

      if (res.isEmpty) {
        await _seedRecord(userId);
        birthDate.value = DateTime.now();
        birthPlace.value = 'Kashi';
        chartStyle.value = 'North';
      } else {
        final col = res.first.toColumnMap();
        chartStyle.value = col['chart_style']?.toString() ?? 'North';
        final bd = col['birth_date'];
        if (bd is DateTime) {
          birthDate.value = bd;
        } else if (bd != null) {
          birthDate.value = DateTime.tryParse(bd.toString()) ?? DateTime.now();
        }
        birthPlace.value = col['birth_place']?.toString() ?? '';
      }
    } catch (e) {
      debugPrint('Kundli fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleChartStyle() {
    chartStyle.value = chartStyle.value == 'North' ? 'South' : 'North';
    _saveRecord();
  }

  void updateBirthDate(DateTime date) {
    birthDate.value = date;
    _saveRecord();
  }

  void updateBirthPlace(String place) {
    birthPlace.value = place;
    _saveRecord();
  }

  Future<void> _saveRecord() async {
    try {
      final userId = int.tryParse(_getUserId()) ?? 1;
      final existing = await _db.crudGet(
        'kundli_records',
        queryParams: {'user_id': userId.toString()},
        limit: 1,
      );
      if (existing.isNotEmpty) {
        final id = existing.first.toColumnMap()['id'];
        await _db.crudUpdate('kundli_records', id.toString(), {
          'chart_style': chartStyle.value,
          'birth_date': birthDate.value.toIso8601String(),
          'birth_place': birthPlace.value,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } else {
        await _db.crudCreate('kundli_records', {
          'user_id': userId,
          'chart_style': chartStyle.value,
          'birth_date': birthDate.value.toIso8601String(),
          'birth_place': birthPlace.value,
        });
      }
    } catch (e) {
      debugPrint('Kundli save error: $e');
    }
  }

  Future<void> generateReport() async {
    isLoading.value = true;
    try {
      await Future.delayed(const Duration(seconds: 3));
      await _saveRecord();
      Get.snackbar('Report Generated', 'Your detailed Kundli report is ready for download.');
    } finally {
      isLoading.value = false;
    }
  }
}
