import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RootController extends GetxController {
  final currentIndex = 0.obs;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  final titles = const [
    'दैनिक / Daily',
    'मंडी / Market',
    'खेत / Farm',
    'समुदाय / Network',
    'पहचान / Passport',
  ];

  bool get showAppBar => false;
  bool get showDrawer => false;

  void openDrawer() {
    scaffoldKey.currentState?.openDrawer();
  }

  void changeIndex(int index) {
    currentIndex.value = index;
  }

  void switchToSangha() {
    currentIndex.value = 3;
  }
}
