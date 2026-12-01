import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';
import '../../../modules/auth/controllers/auth_controller.dart';

class FlashcardReviewController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final cards = <Flashcard>[].obs;
  final currentIndex = 0.obs;
  final isLoading = true.obs;
  final isFlipped = false.obs;
  final sessionCards = 0.obs;
  final sessionCorrect = 0.obs;
  final sessionHard = 0.obs;

  late String deckId;
  late FlashcardDeck deck;

  String get _userId => Get.find<AuthController>().currentUserId;

  @override
  void onInit() {
    super.onInit();
    deckId = Get.parameters['id'] ?? '';
    deck = Get.arguments as FlashcardDeck? ?? FlashcardDeck(id: '', title: '');
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final result = await _db.getFlashcards(deckId);
      cards.assignAll(result);
      cards.shuffle();
    } catch (_) {}
    isLoading.value = false;
  }

  Flashcard? get currentCard => currentIndex.value < cards.length ? cards[currentIndex.value] : null;

  void flip() => isFlipped.value = !isFlipped.value;

  Future<void> rate(int rating) async {
    if (currentCard == null) return;
    sessionCards.value++;
    if (rating >= 3) sessionCorrect.value++;
    if (rating == 1) sessionHard.value++;
    await _db.submitFlashcardReview(currentCard!.id, _userId, rating);
    if (currentIndex.value < cards.length - 1) {
      currentIndex.value++;
      isFlipped.value = false;
    } else {
      currentIndex.value = cards.length; // triggers completion
    }
  }

  bool get isComplete => currentIndex.value >= cards.length;
  double get progress => cards.isEmpty ? 0 : currentIndex.value / cards.length;
}
