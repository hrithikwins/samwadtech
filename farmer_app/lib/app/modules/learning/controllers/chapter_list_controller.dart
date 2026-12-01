import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class ChapterListController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final chapters = <ScriptureChapter>[].obs;
  final scripture = Rxn<Scripture>();
  final isLoading = true.obs;
  final searchQuery = ''.obs;

  late String scriptureId;

  List<ScriptureChapter> get filteredChapters {
    if (searchQuery.value.isEmpty) return chapters;
    return chapters.where((c) =>
      (c.title ?? '').toLowerCase().contains(searchQuery.value.toLowerCase()) ||
      (c.titleSanskrit ?? '').toLowerCase().contains(searchQuery.value.toLowerCase())
    ).toList();
  }

  @override
  void onInit() {
    super.onInit();
    scriptureId = Get.parameters['id'] ?? '';
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _db.getScripture(scriptureId),
        _db.getChapters(scriptureId),
      ]);
      scripture.value = results[0] as Scripture;
      chapters.assignAll(results[1] as List<ScriptureChapter>);
    } catch (_) {}
    isLoading.value = false;
  }
}
