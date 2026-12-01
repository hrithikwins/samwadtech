import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class SanskritLessonController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final lessons = <SanskritLesson>[].obs;
  final course = Rxn<SanskritCourse>();
  final isLoading = true.obs;

  late String courseId;

  @override
  void onInit() {
    super.onInit();
    courseId = Get.parameters['id'] ?? '';
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _db.getSanskritCourse(courseId),
        _db.getLessons(courseId),
      ]);
      course.value = results[0] as SanskritCourse;
      lessons.assignAll(results[1] as List<SanskritLesson>);
    } catch (_) {}
    isLoading.value = false;
  }
}
