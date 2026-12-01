import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/core/theme/app_theme.dart';
import 'app/core/values/translations.dart';
import 'app/data/services/ambient_audio_service.dart';
import 'app/data/services/api_service.dart';
import 'app/data/services/database_service.dart';
import 'app/data/services/farmer_api_service.dart';
import 'app/data/services/notification_service.dart';
import 'app/data/services/offline_sync_service.dart';
import 'app/data/services/cache_service.dart';
import 'app/data/services/secure_config.dart';
import 'app/data/services/realtime_communication_service.dart';
import 'app/modules/auth/controllers/auth_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/core/services/log_service.dart';
import 'app/core/values/localization_controller.dart';
import 'app/core/navigation/deep_links.dart';
import 'app/modules/learning/views/learning_voice_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment with validation
  await SecureConfig.loadAndValidate();

  await GetStorage.init();

  LogService.to;

  Get.put(DatabaseService());
  Get.put(AuthController());
  Get.put(FarmerApiService());

  try {
    await Get.putAsync(() => CacheService().init());
    await Get.putAsync(() => ApiService().init());
    await Get.putAsync(() => AmbientAudioService().init());
    await Get.putAsync(() => NotificationService().init());
    await Get.putAsync(() => OfflineSyncService().init());
  } catch (e) {
    debugPrint('Service init error: $e');
  }

  Get.put(LocalizationController(), permanent: true);
  DeepLinkHandler.setup();

  runApp(
    GetMaterialApp(
      title: "Samwad Kisan • किसान साथी",
      theme: AppTheme.light,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: const Locale('hi', 'IN'),
      fallbackLocale: const Locale('hi', 'IN'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      routingCallback: (routing) {
        if (routing != null) {
          debugPrint("[Navigation] Screen: ${routing.current}");
          try {
            RealtimeCommunicationService.to.currentRoute.value = routing.current;
          } catch (_) {}
        }
      },
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            const LearningVoiceOverlay(),
          ],
        );
      },
    ),
  );
}