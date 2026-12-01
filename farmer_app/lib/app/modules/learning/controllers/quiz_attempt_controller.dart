import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';
import '../../../modules/auth/controllers/auth_controller.dart';

class QuizAttemptController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final questions = <QuizQuestion>[].obs;
  final currentIndex = 0.obs;
  final isLoading = true.obs;
  final selectedAnswer = Rxn<String>();
  final hasAnswered = false.obs;
  final answers = <AnswerRecord>[].obs;
  final score = 0.obs;
  final timeRemaining = 0.obs;

  late String quizId;
  late Quiz quiz;
  final stopwatch = Stopwatch();

  String get _userId => Get.find<AuthController>().currentUserId;

  @override
  void onInit() {
    super.onInit();
    quizId = Get.parameters['id'] ?? '';
    quiz = Get.arguments as Quiz? ?? Quiz(id: '', title: '', quizType: '');
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final result = await _db.getQuizQuestions(quizId);
      questions.assignAll(result);
      if (quiz.timeLimitSec != null) timeRemaining.value = quiz.timeLimitSec!;
      stopwatch.start();
    } catch (_) {}
    isLoading.value = false;
  }

  QuizQuestion? get currentQuestion =>
      currentIndex.value < questions.length ? questions[currentIndex.value] : null;

  void submitAnswer(String answer) {
    if (hasAnswered.value) return;
    selectedAnswer.value = answer;
    hasAnswered.value = true;
    final correct = answer == currentQuestion?.correctAnswer;
    answers.add(AnswerRecord(
      questionId: currentQuestion!.id,
      submitted: answer,
      correct: correct,
    ));
    if (correct) score.value += currentQuestion?.points ?? 1;
  }

  void next() {
    if (currentIndex.value < questions.length - 1) {
      currentIndex.value++;
      selectedAnswer.value = null;
      hasAnswered.value = false;
    }
  }

  bool get isLast => currentIndex.value >= questions.length - 1;

  Future<void> finish() async {
    stopwatch.stop();
    final result = await _db.submitQuizAttempt(
      quizId,
      _userId,
      answers.toList(),
    );
    Get.offNamed('/learning/quizzes/$quizId/results', arguments: result);
  }

  @override
  void onClose() {
    stopwatch.stop();
    super.onClose();
  }
}
