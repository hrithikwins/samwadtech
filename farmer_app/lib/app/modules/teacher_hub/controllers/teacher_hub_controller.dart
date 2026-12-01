import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../auth/controllers/auth_controller.dart';
import 'package:dharma_kendra/app/core/entity_hub/entity_hub_controller.dart';
import 'package:dharma_kendra/app/core/entity_hub/entity_type.dart';
import 'package:dharma_kendra/app/data/services/learning_aggregate_service.dart';
import 'package:dharma_kendra/domain/learning/entities/learning_framework.dart';

class TeacherHubController extends EntityHubController {
  final LearningAggregateService _learningService = LearningAggregateService();

  final teacherProfile = Rxn<TeacherProfile>();
  final courses = <dynamic>[].obs;

  TeacherHubController({required String teacherId})
      : super(entityType: EntityType.teacher, entityId: teacherId);

  @override
  Future<void> fetchAll() async {
    isLoading.value = true;
    try {
      await Future.wait([
        fetchTeacherData(),
        fetchOrganization(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchTeacherData() async {
    try {
      final hubData = await _learningService.getHubData(_getUserId());
      if (hubData.recommendedCourses.isNotEmpty) {
        courses.assignAll(hubData.recommendedCourses.map((c) => c.title).toList());
      }
    } catch (e) {
      // Teacher data will be served by LearningEngine once fully implemented
    }
  }

  Future<void> fetchCourses() async {
    try {
      // Would use LearningRepository to get teacher's courses
    } catch (e) {
      courses.value = [];
    }
  }

  String _getUserId() {
    try {
      if (Get.isRegistered<AuthController>()) {
        final uid = Get.find<AuthController>().currentUserId;
        if (uid.isNotEmpty) return uid;
      }
      return GetStorage().read('user_id')?.toString() ?? '1';
    } catch (_) {
      return '1';
    }
  }
}
