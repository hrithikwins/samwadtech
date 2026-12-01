import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

import '../../../core/utils/sanskrit_transliteration.dart';

class StotramBrowseController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final stotrams = <Stotram>[].obs;
  final isLoading = true.obs;
  final isMoreLoading = false.obs;
  final selectedDeity = Rxn<String>();
  final searchQuery = ''.obs;

  final deities = ['Shiva', 'Vishnu', 'Devi', 'Ganesha', 'Surya'];

  int _page = 1;
  final int _limit = 20;
  bool _hasMore = true;

  @override
  void onInit() {
    super.onInit();
    debounce(searchQuery, (_) => refreshData(), time: const Duration(milliseconds: 500));
    fetch();
  }

  Future<void> refreshData({bool clearItems = true}) async {
    _page = 1;
    _hasMore = true;
    if (clearItems) {
      stotrams.clear();
    }
    await fetch();
  }

  Future<void> fetch() async {
    if (!_hasMore) return;
    
    if (_page == 1 && stotrams.isEmpty) {
      isLoading.value = true;
    } else {
      isMoreLoading.value = true;
    }

    try {
      final result = await _db.getStotrams(deity: selectedDeity.value);
      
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
        stotrams.assignAll(paginated);
      } else {
        stotrams.addAll(paginated);
      }
      _page++;
    } catch (_) {}
    
    isLoading.value = false;
    isMoreLoading.value = false;
  }

  void filterBy(String? deity) {
    selectedDeity.value = deity;
    refreshData(clearItems: false);
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
  }
}
