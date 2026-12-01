import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class SanskritCoursesController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final courses = <SanskritCourse>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final result = await _db.getSanskritCourses();
      courses.assignAll(result);
    } catch (_) {}
    isLoading.value = false;
  }
}
