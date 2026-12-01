import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class FlashcardDecksController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final decks = <FlashcardDeck>[].obs;
  final isLoading = true.obs;
  final isMoreLoading = false.obs;
  final searchQuery = ''.obs;

  int _page = 1;
  final int _limit = 20;
  bool _hasMore = true;

  @override
  void onInit() {
    super.onInit();
    debounce(searchQuery, (_) => refreshData(), time: const Duration(milliseconds: 500));
    fetch();
  }

  Future<void> refreshData() async {
    _page = 1;
    _hasMore = true;
    decks.clear();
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
      final result = await _db.getFlashcardDecks();
      
      var filtered = result;
      if (searchQuery.value.isNotEmpty) {
        final q = searchQuery.value.toLowerCase();
        filtered = filtered.where((d) => d.title.toLowerCase().contains(q) || (d.description?.toLowerCase().contains(q) ?? false)).toList();
      }

      final offset = (_page - 1) * _limit;
      final paginated = filtered.skip(offset).take(_limit).toList();

      if (paginated.length < _limit) {
        _hasMore = false;
      }

      if (_page == 1) {
        decks.assignAll(paginated);
      } else {
        decks.addAll(paginated);
      }
      _page++;
    } catch (_) {}
    
    isLoading.value = false;
    isMoreLoading.value = false;
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
  }
}
