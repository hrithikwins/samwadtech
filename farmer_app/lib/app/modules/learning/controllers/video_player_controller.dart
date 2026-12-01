import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';
import '../../../modules/auth/controllers/auth_controller.dart';

class VideoPlayerController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final video = Rxn<VideoTutorial>();
  final isLoading = true.obs;
  final isPlaying = false.obs;
  final position = 0.obs;
  final isCompleted = false.obs;

  late String videoId;

  String get _userId => Get.find<AuthController>().currentUserId;

  @override
  void onInit() {
    super.onInit();
    videoId = Get.parameters['id'] ?? '';
    fetch();
  }

  Future<void> fetch() async {
    isLoading.value = true;
    try {
      final v = await _db.getVideoTutorials();
      video.value = v.firstWhere((v) => v.id == videoId);
    } catch (_) {}
    isLoading.value = false;
  }

  void play() => isPlaying.value = true;
  void pause() => isPlaying.value = false;

  void seekTo(int sec) {
    position.value = sec;
  }

  void markComplete() {
    isCompleted.value = true;
    _db.updateVideoProgress(videoId, _userId, position.value, true);
  }

  void saveProgress() {
    _db.updateVideoProgress(videoId, _userId, position.value, false);
  }
}
