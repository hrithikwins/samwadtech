import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class VerseReaderController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final verses = <Verse>[].obs;
  final currentIndex = 0.obs;
  final isLoading = true.obs;
  final showTranslation = true.obs;
  final showWordByWord = true.obs;

  final selectedLanguage = 'Hindi'.obs;

  late String chapterId;
  late ScriptureChapter chapter;

  @override
  void onInit() {
    super.onInit();
    chapterId = Get.parameters['chapterId'] ?? '';
    chapter = Get.arguments as ScriptureChapter? ?? ScriptureChapter(id: '', scriptureId: '', number: 0);
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final result = await _db.getVerses(chapterId);
      verses.assignAll(result);
      if (verses.isNotEmpty) {
        // Automatically adjust selected language if Hindi isn't available
        final available = getAvailableLanguages(verses[0]);
        if (available.isNotEmpty && !available.contains(selectedLanguage.value)) {
          selectedLanguage.value = available.first;
        }
      }
    } catch (_) {}
    isLoading.value = false;
  }

  Verse? get currentVerse => currentIndex.value < verses.length ? verses[currentIndex.value] : null;

  void next() {
    if (currentIndex.value < verses.length - 1) currentIndex.value++;
  }

  void previous() {
    if (currentIndex.value > 0) currentIndex.value--;
  }

  void goToIndex(int index) {
    if (index >= 0 && index < verses.length) currentIndex.value = index;
  }

  String get progressText => '${currentIndex.value + 1}/${verses.length}';

  List<String> getAvailableLanguages(Verse v) {
    final list = <String>[];
    if (v.translationHindi != null && v.translationHindi!.trim().isNotEmpty) list.add('Hindi');
    if (v.translationEnglish != null && v.translationEnglish!.trim().isNotEmpty) list.add('English');
    if (v.translationTelugu != null && v.translationTelugu!.trim().isNotEmpty) list.add('Telugu');
    if (v.translationTamil != null && v.translationTamil!.trim().isNotEmpty) list.add('Tamil');
    if (v.translationKannada != null && v.translationKannada!.trim().isNotEmpty) list.add('Kannada');
    if (v.translationOdia != null && v.translationOdia!.trim().isNotEmpty) list.add('Odia');
    return list;
  }

  String? getTranslation(Verse v, String language) {
    switch (language) {
      case 'Hindi': return v.translationHindi;
      case 'English': return v.translationEnglish;
      case 'Telugu': return v.translationTelugu;
      case 'Tamil': return v.translationTamil;
      case 'Kannada': return v.translationKannada;
      case 'Odia': return v.translationOdia;
      default: return null;
    }
  }
}
