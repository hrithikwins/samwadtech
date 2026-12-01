import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/institution_topic_chat_controller.dart';

class InstitutionTopicChatView extends StatefulWidget {
  const InstitutionTopicChatView({super.key});

  @override
  State<InstitutionTopicChatView> createState() => _InstitutionTopicChatViewState();
}

class _InstitutionTopicChatViewState extends State<InstitutionTopicChatView> {
  late final InstitutionTopicChatController _controller;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _typingTimer;
  bool _isTypingSent = false;

  @override
  void initState() {
    super.initState();
    // Initialize controller. Since this view is navigated to using Get.to, 
    // we use Get.put to instantiate a fresh controller for the given route/arguments.
    _controller = Get.put(InstitutionTopicChatController());

    // Scroll to bottom on new message
    _controller.chatMessages.listen((_) {
      _scrollToBottom();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _onTextChanged(String text) {
    if (text.trim().isEmpty) {
      if (_isTypingSent) {
        _controller.sendTypingStopped();
        _isTypingSent = false;
      }
      return;
    }

    if (!_isTypingSent) {
      _controller.sendTyping();
      _isTypingSent = true;
    }

    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      if (_isTypingSent) {
        _controller.sendTypingStopped();
        _isTypingSent = false;
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;

    if (_isTypingSent) {
      _controller.sendTypingStopped();
      _isTypingSent = false;
      _typingTimer?.cancel();
    }

    _controller.sendMessage(text);
    _messageController.clear();
    _scrollToBottom();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    // Delete the controller since it is transient to this screen
    Get.delete<InstitutionTopicChatController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _controller.topicTitle,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _controller.institutionName,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (_controller.isLoading.value && _controller.chatMessages.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final messages = _controller.chatMessages;
              final isSomeOneTyping = _controller.isTyping.value;

              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: messages.length + (isSomeOneTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == messages.length) {
                    return _buildTypingIndicator();
                  }

                  final msg = messages[index];
                  final isMe = msg['is_me'] as bool;
                  final senderName = msg['senderName'] as String;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment:
                          isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!isMe)
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: AppColors.templeGold.withOpacity(0.2),
                            child: const Icon(Icons.account_balance,
                                size: 14, color: AppColors.templeGold),
                          ),
                        if (!isMe) const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? AppColors.governmentBlue.withOpacity(0.1)
                                  : AppColors.searchBg,
                              borderRadius: BorderRadius.circular(12),
                              border: isMe
                                  ? Border.all(
                                      color: AppColors.governmentBlue.withOpacity(0.3))
                                  : Border.all(color: Colors.transparent),
                            ),
                            child: Column(
                              crossAxisAlignment: isMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                if (!isMe)
                                  Text(
                                    senderName,
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.heritageBrown,
                                    ),
                                  ),
                                if (!isMe) const SizedBox(height: 4),
                                Text(
                                  msg['content'] as String,
                                  style: GoogleFonts.inter(
                                      fontSize: 14, color: AppColors.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isMe) const SizedBox(width: 8),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.templeGold.withOpacity(0.2),
            child: const Icon(Icons.account_balance,
                size: 14, color: AppColors.templeGold),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.searchBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Someone is typing...',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.warmWhite)),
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
                  decoration: const InputDecoration(
                    hintText: 'Type a message...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  style: GoogleFonts.inter(fontSize: 15),
                  onChanged: _onTextChanged,
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: _sendMessage,
              child: const CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.governmentBlue,
                child: Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
