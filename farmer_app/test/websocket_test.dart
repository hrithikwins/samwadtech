import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/data/services/secure_config.dart';
import 'package:dharma_kendra/app/data/services/realtime_communication_service.dart';
import 'package:dharma_kendra/app/data/services/learning_api_service.dart';

import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:dharma_kendra/app/data/services/database_service.dart';
import 'package:dharma_kendra/app/modules/auth/controllers/auth_controller.dart';

void main() {
  test('Test scriptures, chapters, verses, quizzes, and activity fetch via WebSocket', () async {
    // Override target platform to macOS during unit test to avoid 10.0.2.2 rewrite
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    // Set up Mock Path Provider Channel
    TestWidgetsFlutterBinding.ensureInitialized();
    const MethodChannel channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      return '.';
    });

    // Initialize GetStorage (needed for AuthController)
    await GetStorage.init('websocket_test');

    // Load config (expected to be injected via --dart-define-from-file)
    await SecureConfig.loadAndValidate();
    
    print("WebSocket URL configured: ${SecureConfig.get('PHOENIX_SOCKET_URL')}");

    // Put dependencies
    Get.put(DatabaseService());
    Get.put(AuthController());

    // Initialize RealtimeCommunicationService
    final websocketService = Get.put(RealtimeCommunicationService());
    await websocketService.init();

    // Wait a couple of seconds for socket to connect
    await Future.delayed(const Duration(seconds: 3));

    print("WebSocket Connected status: ${websocketService.socketConnected.value}");

    // Initialize LearningApiService
    final apiService = Get.put(LearningApiService());
    await apiService.init();

    try {
      // 1. Fetch Scriptures
      final scriptures = await apiService.getScriptures();
      print("SUCCESS: Fetched ${scriptures.length} scriptures");
      expect(scriptures, isNotEmpty);

      // 2. Fetch Chapters for the first scripture
      final firstScripture = scriptures.first;
      final chapters = await apiService.getChapters(firstScripture.id);
      print("SUCCESS: Fetched ${chapters.length} chapters for scripture ${firstScripture.title}");

      // 3. Fetch Verses for the first chapter if it exists
      if (chapters.isNotEmpty) {
        final firstChapter = chapters.first;
        final verses = await apiService.getVerses(firstChapter.id);
        print("SUCCESS: Fetched ${verses.length} verses for chapter ${firstChapter.title}");
      } else {
        print("No chapters found for scripture ${firstScripture.title}, skipping verses fetch.");
      }

      // 4. Fetch Quizzes
      final quizzes = await apiService.getQuizzes();
      print("SUCCESS: Fetched ${quizzes.length} quizzes");

      // 5. Fetch User Activity (even if empty, shouldn't crash)
      final activities = await apiService.getUserActivity('00000000-0000-0000-0000-000000000000');
      print("SUCCESS: Fetched ${activities.length} user activities");

    } catch (e, stack) {
      print("ERROR DURING WEBSOCKET TEST: $e");
      print(stack);
      rethrow;
    } finally {
      // Reset override
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
