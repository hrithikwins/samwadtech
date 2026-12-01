import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/hub_service.dart';
import '../models/hub_participant.dart';
import 'media_controller.dart';

class HubController extends GetxController {
  final HubService _hubService = HubService.to;
  late final MediaController _mediaController;

  final chatInputController = TextEditingController();
  final chatScrollController = ScrollController();
  final selectedTab = 0.obs;
  final connecting = true.obs;

  HubService get service => _hubService;
  bool get isConnected => _hubService.joined.value;
  bool get isDialogConnected => _hubService.protooConnected;

  @override
  void onInit() {
    super.onInit();
    _mediaController = Get.find<MediaController>();
  }

  @override
  void onClose() {
    chatInputController.dispose();
    chatScrollController.dispose();
    super.onClose();
  }

  Future<void> connectToHub([String? hubId]) async {
    connecting.value = true;
    _hubService.error.value = null;
    await _hubService.connect(hubId);
    connecting.value = false;
    if (_hubService.joined.value) {
      _hubService.startPositionSync();
    }
  }

  void disconnectFromHub() {
    _hubService.disconnect();
    _mediaController.disposeStream();
  }

  void sendChat() {
    final text = chatInputController.text.trim();
    if (text.isEmpty) return;
    _hubService.sendChat(text);
    chatInputController.clear();
  }

  void handleDragUpdate(double dx, double dy) {
    const speed = 0.05;
    final yaw = _hubService.localRotation.value;
    final cosY = cos(yaw);
    final sinY = sin(yaw);

    _hubService.moveLocal(
      (dx * cosY - dy * sinY) * speed,
      (dx * sinY + dy * cosY) * speed,
    );
  }

  int get participantCount => _hubService.participantList.length;
  List<HubParticipant> get participants => _hubService.participantList;

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chatScrollController.hasClients) {
        chatScrollController.animateTo(
          chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
