import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_aggregate_service.dart';
import '../../../modules/auth/controllers/auth_controller.dart';

class CourseDetailController extends GetxController {
  final _service = Get.find<LearningAggregateService>();

  final courseDetail = Rxn<CourseDetail>();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    final courseId = Get.parameters['id'];
    if (courseId != null) {
      fetchCourseDetail(courseId);
    } else {
      Get.snackbar("Error", "No Course ID provided");
    }
  }

  String get _userId => Get.find<AuthController>().currentUserId;

  Future<void> fetchCourseDetail(String courseId) async {
    isLoading.value = true;
    try {
      courseDetail.value = await _service.getCourseDetails(courseId, _userId);
    } catch (e) {
      Get.snackbar("Error", "Failed to load course details");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> enroll() async {
    if (courseDetail.value == null) return;

    isLoading.value = true;
    try {
      final success = await _service.enrollInCourse(courseDetail.value!.course.id, _userId);
      if (success) {
        courseDetail.value = CourseDetail(
          course: courseDetail.value!.course,
          modules: courseDetail.value!.modules,
          lessons: courseDetail.value!.lessons,
          teacher: courseDetail.value!.teacher,
          teacherName: courseDetail.value!.teacherName,
          studentCount: courseDetail.value!.studentCount + 1,
          isEnrolled: true,
        );
        Get.snackbar("Success", "Enrolled in course!");
      }
    } catch (e) {
      Get.snackbar("Error", "Enrollment failed");
    } finally {
      isLoading.value = false;
    }
  }
}
