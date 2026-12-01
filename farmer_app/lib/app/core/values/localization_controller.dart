import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocalizationController extends GetxController {
  final RxString currentLocale = 'en_US'.obs;
  final RxList<String> supportedLocales = ['en_US', 'hi_IN'].obs;

  @override
  void onInit() {
    super.onInit();
    final locale = Get.locale;
    if (locale != null) {
      final code = '${locale.languageCode}_${locale.countryCode ?? "IN"}';
      if (supportedLocales.contains(code)) {
        currentLocale.value = code;
      }
    }
  }

  void updateLanguage(String code) {
    if (supportedLocales.contains(code)) {
      currentLocale.value = code;
      final parts = code.split('_');
      Get.updateLocale(Locale(parts[0], parts[1]));
    }
  }
}
