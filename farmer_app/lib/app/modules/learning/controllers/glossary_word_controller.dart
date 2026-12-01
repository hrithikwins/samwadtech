import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class GlossaryWordController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final word = Rxn<GlossaryWord>();
  final isLoading = true.obs;

  late String wordId;

  @override
  void onInit() {
    super.onInit();
    wordId = Get.parameters['id'] ?? '';
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      word.value = await _db.getGlossaryWord(wordId);
    } catch (_) {}
    isLoading.value = false;
  }
}
