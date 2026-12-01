import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class StotramDetailController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final stotram = Rxn<Stotram>();
  final verses = <StotramVerse>[].obs;
  final currentIndex = 0.obs;
  final isLoading = true.obs;
  final isPlaying = false.obs;
  final showTranslation = true.obs;
  final repetitionMode = 1.obs;

  late String stotramId;

  @override
  void onInit() {
    super.onInit();
    stotramId = Get.parameters['id'] ?? '';
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _db.getStotram(stotramId),
        _db.getStotramVerses(stotramId),
      ]);
      stotram.value = results[0] as Stotram;
      verses.assignAll(results[1] as List<StotramVerse>);
    } catch (_) {}
    isLoading.value = false;
  }

  StotramVerse? get currentVerse =>
      currentIndex.value < verses.length ? verses[currentIndex.value] : null;

  bool get hasAudio {
    final audio = stotram.value?.fullAudioUrl;
    if (audio != null && audio.isNotEmpty) return true;
    return verses.any((v) => v.audioUrl != null && v.audioUrl!.isNotEmpty);
  }

  void next() {
    if (currentIndex.value < verses.length - 1) currentIndex.value++;
  }

  void previous() {
    if (currentIndex.value > 0) currentIndex.value--;
  }

  void goToVerse(int index) {
    if (index >= 0 && index < verses.length) currentIndex.value = index;
  }

  void togglePlay() => isPlaying.value = !isPlaying.value;
  void toggleTranslation() => showTranslation.value = !showTranslation.value;
  void setRepetition(int n) => repetitionMode.value = n;
}
