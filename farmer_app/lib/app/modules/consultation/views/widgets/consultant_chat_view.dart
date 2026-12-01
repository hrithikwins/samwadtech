import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/dharma_typography.dart';
import '../../../../core/utils/time_utils.dart';
import '../../controllers/consultation_room_controller.dart';

class ConsultantChatView extends StatefulWidget {
  final String roomId;
  final String providerName;
  final bool isAnonymous;
  final String? userAlias;
  final bool isArchived;

  const ConsultantChatView({
    super.key,
    required this.roomId,
    required this.providerName,
    required this.isAnonymous,
    this.userAlias,
    required this.isArchived,
  });

  @override
  State<ConsultantChatView> createState() => _ConsultantChatViewState();
}

class _ConsultantChatViewState extends State<ConsultantChatView> {
  late final ConsultationRoomController _controller;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _typingTimer;
  bool _isTypingSent = false;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<ConsultationRoomController>();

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Obx(() {
            final messages = _controller.chatMessages;
            final isConsultantTyping = _controller.isTyping.value;

            return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: messages.length + (isConsultantTyping ? 1 : 0),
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
                          backgroundColor:
                              AppColors.templeGold.withOpacity(0.2),
                          child: const Icon(Icons.psychology,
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
                                    color: AppColors.governmentBlue
                                        .withOpacity(0.3))
                                : Border.all(color: Colors.transparent),
                          ),
                          child: Column(
                            crossAxisAlignment: isMe
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              if (!isMe || widget.isAnonymous)
                                Text(
                                  senderName,
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isMe
                                        ? AppColors.governmentBlue
                                        : AppColors.heritageBrown,
                                  ),
                                ),
                              if (!isMe || widget.isAnonymous)
                                const SizedBox(height: 4),
                              Text(
                                msg['content'] as String,
                                style: DharmaTypography.body(
                                    fontSize: 14, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 3),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  TimeUtils.formatMessageBubbleTime(msg['timestamp'] ?? msg['time']),
                                  style: DharmaTypography.caption(
                                    fontSize: 9.5,
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isMe) const SizedBox(width: 8),
                      if (isMe && widget.isAnonymous)
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.grey.shade300,
                          child: const Icon(Icons.person_outline,
                              size: 14, color: Colors.grey),
                        ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
        if (!widget.isArchived) _buildInputBar(),
        if (widget.isArchived)
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.searchBg,
            child: Center(
              child: Text('This room is archived and read-only.',
                  style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)),
            ),
          )
      ],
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
            child: const Icon(Icons.psychology,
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
              '${widget.providerName} is typing...',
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
            IconButton(
              icon: const Icon(Icons.attach_file,
                  color: AppColors.governmentBlue),
              onPressed: () {},
            ),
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
                    hintText: 'Type a message...',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  style: GoogleFonts.inter(fontSize: 15),
                  onChanged: _onTextChanged,
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: _sendMessage,
              child: CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.governmentBlue,
                child: const Icon(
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
