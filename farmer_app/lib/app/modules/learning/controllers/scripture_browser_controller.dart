import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

import '../../../core/utils/sanskrit_transliteration.dart';

class ScriptureBrowserController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final scriptures = <Scripture>[].obs;
  final isLoading = true.obs;
  final isMoreLoading = false.obs;
  final selectedCategory = Rxn<String>();
  final searchQuery = ''.obs;

  final categories = ['veda', 'upanishad', 'purana', 'smriti', 'itihasa', 'darshana_sutra', 'stotra_sangraha'];

  int _page = 1;
  final int _limit = 20;
  bool _hasMore = true;

  String get categoryLabel => selectedCategory.value != null
      ? (scriptures.where((s) => s.category == selectedCategory.value).isNotEmpty 
          ? scriptures.where((s) => s.category == selectedCategory.value).first.categoryLabel
          : 'All')
      : 'All';

  @override
  void onInit() {
    super.onInit();
    debounce(searchQuery, (_) => refreshData(), time: const Duration(milliseconds: 500));
    fetch();
  }

  Future<void> refreshData() async {
    _page = 1;
    _hasMore = true;
    scriptures.clear();
    await fetch();
  }

  Future<void> fetch() async {
    if (!_hasMore) return;
    
    if (_page == 1) {
      isLoading.value = true;
    } else {
      isMoreLoading.value = true;
    }

    try {
      final result = await _db.getScriptures(category: selectedCategory.value);
      
      var filtered = result;
      if (searchQuery.value.isNotEmpty) {
        final q = searchQuery.value;
        filtered = filtered.where((s) =>
            SanskritTransliteration.matches(s.title, q) ||
            SanskritTransliteration.matches(s.titleSanskrit ?? '', q) ||
            SanskritTransliteration.matches(s.description ?? '', q)
        ).toList();
      }

      final offset = (_page - 1) * _limit;
      final paginated = filtered.skip(offset).take(_limit).toList();

      if (paginated.length < _limit) {
        _hasMore = false;
      }

      if (_page == 1) {
        scriptures.assignAll(paginated);
      } else {
        scriptures.addAll(paginated);
      }
      _page++;
    } catch (_) {}
    
    isLoading.value = false;
    isMoreLoading.value = false;
  }

  void filterBy(String? category) {
    selectedCategory.value = category;
    refreshData();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
  }
}
