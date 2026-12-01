import 'dart:async';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class GlossarySearchController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final results = <GlossaryWord>[].obs;
  final isLoading = false.obs;
  final query = ''.obs;
  final recentSearches = <String>[].obs;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args['q'] != null) {
      query.value = args['q'] as String;
      search(args['q'] as String);
    }
  }

  void onQueryChanged(String value) {
    query.value = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (value.length >= 2) {
        search(value);
      } else {
        results.clear();
      }
    });
  }

  Future<void> search(String q) async {
    isLoading.value = true;
    try {
      final r = await _db.searchGlossary(q);
      results.assignAll(r);
      if (!recentSearches.contains(q)) {
        recentSearches.insert(0, q);
        if (recentSearches.length > 10) recentSearches.removeLast();
      }
    } catch (_) {}
    isLoading.value = false;
  }

  void clearRecent() => recentSearches.clear();

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }
}
