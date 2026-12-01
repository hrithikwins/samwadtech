import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

import '../../auth/controllers/auth_controller.dart';

class SanskritExerciseController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final exercises = <SanskritExercise>[].obs;
  final currentIndex = 0.obs;
  final isLoading = true.obs;
  final selectedAnswer = Rxn<String>();
  final hasAnswered = false.obs;
  final isCorrect = false.obs;
  final score = 0.obs;

  late String lessonId;
  late SanskritLesson lesson;

  @override
  void onInit() {
    super.onInit();
    lessonId = Get.parameters['id'] ?? '';
    lesson = Get.arguments as SanskritLesson? ?? SanskritLesson(id: '', lessonType: '', order: 0);
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final result = await _db.getExercises(lessonId);
      exercises.assignAll(result);
    } catch (_) {}
    isLoading.value = false;
  }

  SanskritExercise? get currentExercise =>
      currentIndex.value < exercises.length ? exercises[currentIndex.value] : null;

  void submitAnswer(String answer) {
    if (hasAnswered.value) return;
    selectedAnswer.value = answer;
    hasAnswered.value = true;
    isCorrect.value = answer == currentExercise?.correctAnswer;
    if (isCorrect.value) score.value++;
  }

  void next() {
    if (currentIndex.value < exercises.length - 1) {
      currentIndex.value++;
      selectedAnswer.value = null;
      hasAnswered.value = false;
      isCorrect.value = false;
    }
  }

  Future<void> complete() async {
    final userId = Get.find<AuthController>().currentUserId;
    final totalXp = exercises.fold<int>(0, (sum, e) => sum + (e.xpReward ?? 10));
    try {
      await _db.submitLessonCompletion(lessonId, totalXp, userId);
    } catch (_) {}
    currentIndex.value = exercises.length; // Triggers showing the completion screen
  }

  bool get isLast => currentIndex.value >= exercises.length - 1;
  double get progress => exercises.isEmpty ? 0 : (currentIndex.value / exercises.length);
}
