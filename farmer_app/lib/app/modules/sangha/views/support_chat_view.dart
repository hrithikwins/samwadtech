import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_markdown.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../auth/controllers/auth_controller.dart';
import 'widgets/call_overlay_widget.dart' show CallOverlayWidget, CallRole;

class SupportChatView extends StatefulWidget {
  const SupportChatView({super.key});

  @override
  State<SupportChatView> createState() => _SupportChatViewState();
}

class _SupportChatViewState extends State<SupportChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _loadMessages(silent: true);
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    try {
      final userId = Get.find<AuthController>().currentUserId;
      final data = await RealtimeCommunicationService.to.pushRequest('learning:lobby', 'get_support_messages', {
        'user_id': userId,
      });
      final list = List<Map<String, dynamic>>.from(data['messages'] ?? []);
      setState(() {
        _messages.clear();
        _messages.addAll(list);
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!silent) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();
    final userId = Get.find<AuthController>().currentUserId;

    setState(() {
      _messages.add({
        'content': text,
        'sender_type': 'user',
        'created_at': DateTime.now().toIso8601String(),
      });
    });
    _scrollToBottom();

    try {
      await RealtimeCommunicationService.to.pushRequest('learning:lobby', 'send_support_message', {
        'user_id': userId,
        'content': text,
        'sender_type': 'user',
      });
      _loadMessages(silent: true);
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _startCall(bool isVideo) {
    Get.dialog(
      CallOverlayWidget(
        entityName: 'Dharma Kendra Support',
        entityId: '',
        isVideo: isVideo,
        role: CallRole.caller,
      ),
      useSafeArea: false,
      barrierColor: Colors.black,
    );
  }

  @override
  Widget build(BuildContext context) {
    const welcomeMessage = "welcome to Dharma Kendra, your profile is 'unverified', your interaction is limited, after your profile is verified, you can see other users and institutions and follow them, interact with them... feel free to 'learn' and 'explore'...";

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1.5,
        leadingWidth: 80,
        leading: InkWell(
          onTap: () => Get.back(),
          child: const Row(
            children: [
              SizedBox(width: 8),
              Icon(Icons.arrow_back, color: AppColors.governmentBlue),
              SizedBox(width: 4),
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.governmentBlue,
                child: Icon(Icons.support_agent, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Dharma Kendra',
                  style: DharmaTypography.title(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.verified, color: Colors.green, size: 16),
              ],
            ),
            Text(
              'Official Account',
              style: DharmaTypography.caption(
                fontSize: 11,
                color: Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam, color: AppColors.governmentBlue),
            onPressed: () => _startCall(true),
          ),
          IconButton(
            icon: const Icon(Icons.call, color: AppColors.governmentBlue),
            onPressed: () => _startCall(false),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppColors.governmentBlue),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    children: [
                      Center(
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF9C4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFF176)),
                          ),
                          child: Text(
                            welcomeMessage,
                            textAlign: TextAlign.center,
                            style: DharmaTypography.bodyStyle(
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                      ..._messages.map((msg) {
                        final isAdmin = msg['sender_type'] == 'admin';
                        return Align(
                          alignment: isAdmin ? Alignment.centerLeft : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.75,
                            ),
                            decoration: BoxDecoration(
                              color: isAdmin ? Colors.white : AppColors.governmentBlue,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: isAdmin ? Radius.zero : const Radius.circular(16),
                                bottomRight: isAdmin ? const Radius.circular(16) : Radius.zero,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 2,
                                  offset: Offset(0, 1),
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DharmaMarkdown(
                                  text: msg['content'] ?? '',
                                  baseStyle: DharmaTypography.bodyStyle(
                                    fontSize: 14.5,
                                    color: isAdmin ? AppColors.textPrimary : Colors.white,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.bottomRight,
                                  child: Text(
                                    _formatTime(msg['created_at']),
                                    style: DharmaTypography.caption(
                                      fontSize: 9.5,
                                      color: isAdmin ? Colors.grey : Colors.white70,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFE0E0E0), width: 1),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F3F6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _messageController,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: 'type_a_message'.tr,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        style: DharmaTypography.bodyStyle(fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: const CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.governmentBlue,
                      child: Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      final minute = dt.minute.toString().padLeft(2, '0');
      final hour = dt.hour.toString().padLeft(2, '0');
      return '$hour:$minute';
    } catch (_) {
      return '';
    }
  }
}
