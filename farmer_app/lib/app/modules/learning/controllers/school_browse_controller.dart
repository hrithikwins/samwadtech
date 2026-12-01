import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class SchoolBrowseController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final schools = <PhilosophicalSchool>[].obs;
  final isLoading = true.obs;
  final selectedCategory = Rxn<String>();

  final categories = ['darshana', 'sampradaya'];

  @override
  void onInit() {
    super.onInit();
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final result = await _db.getSchools(category: selectedCategory.value);
      schools.assignAll(result);
    } catch (_) {}
    isLoading.value = false;
  }

  void filterBy(String? category) {
    selectedCategory.value = category;
    fetch();
  }
}
