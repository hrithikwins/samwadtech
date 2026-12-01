import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

class SchoolDetailController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final school = Rxn<PhilosophicalSchool>();
  final isLoading = true.obs;

  late String schoolId;

  @override
  void onInit() {
    super.onInit();
    schoolId = Get.parameters['id'] ?? '';
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      school.value = await _db.getSchool(schoolId);
    } catch (_) {}
    isLoading.value = false;
  }
}
