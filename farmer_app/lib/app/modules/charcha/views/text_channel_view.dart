import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/data/models/charcha_channel_model.dart';
import '../controllers/charcha_controller.dart';
import 'widgets/report_modal.dart';

class TextChannelView extends StatefulWidget {
  final CharchaChannelModel channel;

  const TextChannelView({super.key, required this.channel});

  @override
  State<TextChannelView> createState() => _TextChannelViewState();
}

class _TextChannelViewState extends State<TextChannelView> {
  final controller = CharchaController.to;
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    controller.openChannel(widget.channel);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.governmentBlue),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.tag, color: AppColors.primaryOrange, size: 18),
                const SizedBox(width: 6),
                Text(
                  widget.channel.name,
                  style: DharmaTypography.title(
                    fontWeight: FontWeight.w700,
                    color: AppColors.governmentBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Text(
              widget.channel.description ?? 'Text Discussion Channel',
              style: DharmaTypography.caption(
                color: AppColors.neutral600,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppColors.governmentBlue),
            onPressed: () {
              ReportModal.show(
                context,
                communityId: widget.channel.communityId,
                channelId: widget.channel.id,
                targetName: '#${widget.channel.name}',
                onSubmit: (reason, details) {
                  controller.submitReport(reason, details);
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              final msgs = controller.messages;

              if (msgs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_outlined, size: 48, color: AppColors.neutral300),
                      const SizedBox(height: 8),
                      Text(
                        'No messages yet',
                        style: DharmaTypography.caption(color: AppColors.neutral500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Send the first message to start this discussion!',
                        style: DharmaTypography.caption(color: AppColors.neutral400, fontSize: 11),
                      ),
                    ],
                  ),
                );
              }

              WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: msgs.length,
                itemBuilder: (ctx, index) {
                  final msg = msgs[index];
                  final isMe = msg.senderId == controller.currentUserId;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isMe) ...[
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.governmentBlue.withOpacity(0.1),
                            child: Text(
                              msg.senderName.isNotEmpty ? msg.senderName[0].toUpperCase() : '?',
                              style: const TextStyle(color: AppColors.governmentBlue, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isMe ? AppColors.governmentBlue : AppColors.neutral100,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isMe ? 16 : 4),
                                bottomRight: Radius.circular(isMe ? 4 : 16),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                              children: [
                                if (!isMe)
                                  Text(
                                    msg.senderName,
                                    style: DharmaTypography.caption(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                      color: AppColors.primaryOrange,
                                    ),
                                  ),
                                Text(
                                  msg.content,
                                  style: DharmaTypography.body(
                                    color: isMe ? Colors.white : AppColors.neutral900,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.neutral200)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.neutral100,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.neutral300),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _textController,
                        decoration: InputDecoration(
                          hintText: 'Message #${widget.channel.name}...',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onSubmitted: (val) {
                          if (val.trim().isNotEmpty) {
                            controller.sendMessage(val);
                            _textController.clear();
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send, color: AppColors.governmentBlue),
                    onPressed: () {
                      if (_textController.text.trim().isNotEmpty) {
                        controller.sendMessage(_textController.text);
                        _textController.clear();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
