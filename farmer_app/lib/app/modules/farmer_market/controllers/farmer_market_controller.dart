import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/farmer_api_service.dart';

class FarmerMarketController extends GetxController {
  final FarmerApiService api = Get.put(FarmerApiService());

  final isLoading = true.obs;
  final mandiTicker = <Map<String, dynamic>>[].obs;
  final items = <Map<String, dynamic>>[].obs;
  final selectedFilter = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMarket();
  }

  Future<void> fetchMarket() async {
    isLoading.value = true;
    try {
      final res = await api.getMarket();
      final ticker = (res['mandiTicker'] as List<dynamic>?) ?? [];
      final itemList = (res['items'] as List<dynamic>?) ?? [];

      mandiTicker.assignAll(ticker.map((e) => e as Map<String, dynamic>).toList());
      items.assignAll(itemList.map((e) => e as Map<String, dynamic>).toList());
    } catch (e) {
      debugPrint('Error fetching market: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  List<Map<String, dynamic>> get filteredItems {
    if (selectedFilter.value == 'all') return items;
    return items.where((it) => it['category'] == selectedFilter.value).toList();
  }
}
