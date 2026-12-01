import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:dharma_kendra/app/data/models/learning/learning_models.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';
import 'package:dharma_kendra/app/modules/auth/controllers/auth_controller.dart';
import 'package:dharma_kendra/app/data/services/realtime_communication_service.dart';

class LearningHubController extends GetxController {
  final _db = Get.find<LearningApiService>();
  final _storage = GetStorage();

  final userIdentity = Rxn<StudentIdentity>();
  final activities = <LearningActivity>[].obs;
  final scriptures = <Scripture>[].obs;
  final sanskritCourses = <SanskritCourse>[].obs;
  final stotrams = <Stotram>[].obs;
  final quizList = <Quiz>[].obs;
  final flashcardDecks = <FlashcardDeck>[].obs;
  final videoList = <VideoTutorial>[].obs;
  final schoolList = <PhilosophicalSchool>[].obs;
  final challenges = <Map<String, dynamic>>[].obs;
  final goalsCompleted = 0.obs;
  final totalGoals = 3.obs;
  RxBool get isMuted => Get.find<RealtimeCommunicationService>().isMuted;
  RxBool get isDeafened => Get.find<RealtimeCommunicationService>().isDeafened;

  String _getUserId() {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && user.id.isNotEmpty && user.id != '00000000-0000-0000-0000-000000000000') {
        return user.id;
      }
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
      return '1';
    } catch (_) {
      return '1';
    }
  }

  @override
  void onInit() {
    super.onInit();
    _loadCached();
    fetchAll();
  }

  void _loadCached() {
    final userId = _getUserId();
    final xp = _storage.read('hub_xp') as int? ?? 0;
    final level = _storage.read('hub_level') as String? ?? 'Seeker';
    final streak = _storage.read('hub_streak') as int? ?? 0;
    final lessons = _storage.read('hub_lessons') as int? ?? 0;
    goalsCompleted.value = _storage.read('hub_goals_completed') as int? ?? 0;
    totalGoals.value = _storage.read('hub_total_goals') as int? ?? 3;

    userIdentity.value = StudentIdentity(
      userId: userId,
      currentLevel: level,
      totalLessonsCompleted: lessons,
      programsCompleted: _storage.read('hub_programs') as int? ?? 0,
      streakDays: streak,
      totalXp: xp,
      currentInterests: [],
    );
  }

  void _cacheStats() {
    final identity = userIdentity.value;
    if (identity != null) {
      _storage.write('hub_xp', identity.totalXp);
      _storage.write('hub_level', identity.currentLevel);
      _storage.write('hub_streak', identity.streakDays);
      _storage.write('hub_lessons', identity.totalLessonsCompleted);
      _storage.write('hub_programs', identity.programsCompleted);
    }
    _storage.write('hub_goals_completed', goalsCompleted.value);
    _storage.write('hub_total_goals', totalGoals.value);
    _storage.write('hub_scripture_count', scriptures.length);
    _storage.write('hub_quiz_count', quizList.length);
    _storage.write('hub_flashcard_count', flashcardDecks.length);
  }

  Future<void> fetchAll() async {
    Future<void> safe(String label, Future<void> Function() fn) async {
      try {
        await fn();
      } catch (_) {}
    }

    await Future.wait([
      safe('userProgress', () => _db.getUserProgress(_getUserId()).then((v) {
        userIdentity.value = v;
        _cacheStats();
      })),
      safe('challenges', () => _db.getUserChallenges(_getUserId()).then((v) {
        goalsCompleted.value = v['goals_completed'] as int? ?? 0;
        totalGoals.value = v['total_goals'] as int? ?? 3;
        challenges.assignAll((v['challenges'] as List?)?.cast<Map<String, dynamic>>() ?? []);
        _cacheStats();
      })),
      safe('scriptures', () => _db.getScriptures().then((v) {
        scriptures.assignAll(v);
        _cacheStats();
      })),
      safe('sanskrit', () => _db.getSanskritCourses().then((v) => sanskritCourses.assignAll(v))),
      safe('stotrams', () => _db.getStotrams().then((v) => stotrams.assignAll(v))),
      safe('quizzes', () => _db.getQuizzes().then((v) {
        quizList.assignAll(v);
        _cacheStats();
      })),
      safe('flashcards', () => _db.getFlashcardDecks().then((v) {
        flashcardDecks.assignAll(v);
        _cacheStats();
      })),
      safe('videos', () => _db.getVideoTutorials().then((v) => videoList.assignAll(v))),
      safe('schools', () => _db.getSchools().then((v) => schoolList.assignAll(v))),
      safe('activity', () => _db.getUserActivity(_getUserId()).then((v) => activities.assignAll(v))),
    ]);
  }

  Future<void> refreshData() async {
    await fetchAll();
  }

  String get userId => _getUserId().obs.value;
}
