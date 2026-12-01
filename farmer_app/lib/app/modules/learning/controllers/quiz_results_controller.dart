import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';

class QuizResultsController extends GetxController {
  final attempt = Rxn<QuizAttempt>();
  final quiz = Rxn<Quiz>();

  @override
  void onInit() {
    super.onInit();
    attempt.value = Get.arguments as QuizAttempt?;
  }

  bool get passed => attempt.value?.passed ?? false;

  String get message {
    final p = attempt.value?.percentage ?? 0;
    if (p >= 90) return 'Outstanding!';
    if (p >= 70) return 'Great Job!';
    if (p >= 50) return 'Good Effort';
    return 'Keep Practicing';
  }
}
