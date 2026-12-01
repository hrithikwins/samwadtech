import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_markdown.dart';
import '../../../data/services/offline_sync_service.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../../data/services/api_service.dart';
import '../../communication/models/communication_models.dart';
import 'widgets/call_overlay_widget.dart' show CallOverlayWidget, CallRole;
import 'widgets/recording_overlay_widget.dart' show RecordingOverlayWidget, RecordingCancelState;
import 'widgets/audio_player_widget.dart';
import 'widgets/emoji_reaction_widget.dart';
import 'widgets/reply_preview_widget.dart';
import 'connection_profile_view.dart';
import '../../auth/controllers/auth_controller.dart';
import 'package:get_storage/get_storage.dart';
import '../controllers/sangha_controller.dart';
import '../../../core/utils/time_utils.dart';

enum _UploadState { pending, uploading, completed, failed }

class CustomChatView extends StatefulWidget {
  final Map<String, dynamic> entity;

  const CustomChatView({super.key, required this.entity});

  @override
  State<CustomChatView> createState() => _CustomChatViewState();
}

class _CustomChatViewState extends State<CustomChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  final List<Map<String, dynamic>> _messages = [];
  final RealtimeCommunicationService _rtc = Get.find<RealtimeCommunicationService>();

  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _recordingFilePath;
  Duration _recordDuration = Duration.zero;
  bool _isRecording = false;
  bool _isRecordingLocked = false;
  RecordingCancelState _cancelState = RecordingCancelState.none;
  Offset? _fingerPosition;
  final GlobalKey _recordingOverlayKey = GlobalKey();
  Timer? _recordTimer;

  StreamSubscription? _incomingSub;
  StreamSubscription? _typingSub;
  StreamSubscription? _callSignalSub;
  StreamSubscription? _statusUpdateSub;
  Timer? _typingTimer;
  bool _isTyping = false;
  String? _currentUserId;

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Set<String> _starredMessageIds = {};

  final Map<String, _UploadState> _uploadStates = {};

  final List<CallLog> _callLogs = [];
  final Map<String, List<Map<String, dynamic>>> _messageReactions = {};

  ReplyTo? _replyTo;

  String get _entityName => widget.entity['name'] ?? 'Dharma Buddy';
  String get _entityId =>
      widget.entity['entity_id']?.toString() ?? widget.entity['id']?.toString() ?? '';
  bool get _isUserChat =>
      widget.entity['entity_type'] == 'user' ||
      widget.entity['entity_type'] == 'buddy' ||
      widget.entity['entity_type'] == null;
      
  bool get _isInstitutional => 
      widget.entity['entity_type'] == 'institution' || 
      widget.entity['entity_type'] == 'temple' || 
      widget.entity['entity_type'] == 'organization' ||
      widget.entity['is_verified'] == true;
      
  bool get _isConsultation => 
      widget.entity['entity_type'] == 'consultation' || 
      widget.entity['is_consultation'] == true;

  String get _callLogKey => 'call_logs_${_currentUserId}_$_entityId';
  String get _starredKey => 'starred_messages_${_currentUserId}_$_entityId';

  List<Map<String, dynamic>> get _displayedMessages {
    if (_searchQuery.isEmpty) return _messages;
    return _messages.where((m) {
      final content = m['content']?.toString().toLowerCase() ?? '';
      return content.contains(_searchQuery);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _currentUserId = Get.find<AuthController>().currentUserId;
    _loadStarredMessages();

    _incomingSub = _rtc.incomingPrivateMessages.stream.listen((msgs) {
      if (msgs.isEmpty) return;
      final msg = msgs.last;
      final senderId = msg['sender_id'] as String?;
      if (senderId == _entityId && mounted) {
        final parsed = _msgFromPayload(msg, isMe: false);
        // If it's a delivery/read status acknowledgment
        if (parsed['type'] == 'status_ack' || parsed['content'].toString().startsWith('ack:')) {
          final parts = parsed['content'].toString().split(':');
          if (parts.length >= 3) {
            final ackStatus = parts[1];
            final targetId = parts[2];
            final idx = _messages.indexWhere((m) => m['messageId'] == targetId);
            if (idx != -1) {
              setState(() {
                _messages[idx]['delivery_status'] = ackStatus;
              });
              _persistMessages();
            }
          }
          return;
        }

        parsed['delivery_status'] = 'read';
        setState(() {
          _messages.add(parsed);
        });
        _persistMessages();
        _scrollToBottom();

        // Send read ack back to peer
        final incMsgId = parsed['messageId'] as String? ?? '';
        if (incMsgId.isNotEmpty && _isUserChat) {
          _rtc.sendPrivateMessage(
            targetUserId: _entityId,
            encryptedPayload: 'ack:read:$incMsgId',
            messageType: 'status_ack',
            messageId: 'ack_$incMsgId',
          );
        }
      }
    });

    _statusUpdateSub = OfflineSyncService.to.messageStatusUpdates.listen((update) {
      if (!mounted) return;
      final msgId = update['message_id']?.toString();
      final status = update['status']?.toString();
      if (msgId != null && status != null) {
        final idx = _messages.indexWhere((m) => m['messageId'] == msgId);
        if (idx != -1) {
          setState(() {
            _messages[idx]['delivery_status'] = status;
          });
          _persistMessages();
        }
      }
    });

    _typingSub = _rtc.typingIndicators.stream.listen((_) {
      if (mounted) setState(() {});
    });

    _callSignalSub = _rtc.callSignals.listen((signal) {
      if (signal.isEmpty || !mounted) return;
      final event = signal['event'] as String?;
      final callerId = signal['caller_id']?.toString() ?? signal['user_id']?.toString() ?? '';
      
      if (callerId == _entityId) {
        if (event == 'call_initiate' || event == 'video_call_initiate') {
          final isVideo = event == 'video_call_initiate';
          Get.dialog(
            CallOverlayWidget(
              entityName: _entityName,
              entityId: _entityId,
              isVideo: isVideo,
              entityType: widget.entity['entity_type'] ?? 'user',
              role: CallRole.callee,
              onCallEnd: (duration) {
                if (duration > 0) {
                  _addCallLog(CallType.incoming, duration);
                } else {
                  _addCallLog(CallType.missed, duration);
                }
              },
            ),
            useSafeArea: false,
            barrierColor: Colors.black,
          );
        }
      }
    });

    _loadHistory();
    _loadCallLogs();
  }

  void _loadStarredMessages() {
    try {
      final storage = GetStorage();
      final list = storage.read<List>(_starredKey) ?? [];
      _starredMessageIds.clear();
      _starredMessageIds.addAll(list.cast<String>());
    } catch (_) {}
  }

  void _saveStarredMessages() {
    try {
      final storage = GetStorage();
      storage.write(_starredKey, _starredMessageIds.toList());
    } catch (_) {}
  }

  void _persistMessages() {
    if (_currentUserId != null && _currentUserId != 'anonymous_user') {
      try {
        final storage = GetStorage();
        final key = 'chat_messages_${_currentUserId}_$_entityId';
        storage.write(key, _messages);
      } catch (e) {
        debugPrint('[Chat] Persist messages error: $e');
      }
    }
  }

  void _loadCallLogs() {
    try {
      final storage = GetStorage();
      final stored = storage.read<List>(_callLogKey) ?? [];
      if (stored.isNotEmpty) {
        _callLogs.clear();
        for (final item in stored) {
          final map = Map<String, dynamic>.from(item);
          _callLogs.add(CallLog(
            id: map['id'] ?? '',
            callerName: map['callerName'] ?? '',
            callerId: map['callerId'] ?? '',
            type: CallType.values[map['type'] as int? ?? 0],
            timestamp: DateTime.parse(map['timestamp'] as String),
            durationSeconds: map['durationSeconds'] as int? ?? 0,
          ));
        }
        _callLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      }
    } catch (_) {}
  }

  void _addCallLog(CallType type, int durationSeconds) {
    final log = CallLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      callerName: _entityName,
      callerId: _entityId,
      type: type,
      timestamp: DateTime.now(),
      durationSeconds: durationSeconds,
    );

    final hh = log.timestamp.hour.toString().padLeft(2, '0');
    final mm = log.timestamp.minute.toString().padLeft(2, '0');
    final timeStr = '$hh:$mm';
    final callTypeStr = type == CallType.incoming ? 'Incoming call' : (type == CallType.outgoing ? 'Outgoing call' : 'Missed call');
    final durationStr = durationSeconds > 0 ? ' for ${durationSeconds}s' : '';
    final messageContent = '$callTypeStr$durationStr at $timeStr';

    final callMsg = {
      'content': messageContent,
      'is_me': type == CallType.outgoing,
      'type': 'call',
      'time': timeStr,
      'messageId': log.id,
      'timestamp': log.timestamp.toIso8601String(),
    };

    setState(() {
      _callLogs.insert(0, log);
      _messages.add(callMsg);
    });
    _scrollToBottom();

    try {
      final storage = GetStorage();
      final stored = (storage.read<List>(_callLogKey) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
      stored.insert(0, {
        'id': log.id,
        'callerName': log.callerName,
        'callerId': log.callerId,
        'type': log.type.index,
        'timestamp': log.timestamp.toIso8601String(),
        'durationSeconds': log.durationSeconds,
      });
      if (stored.length > 50) stored.removeRange(50, stored.length);
      storage.write(_callLogKey, stored);

      if (_currentUserId != null && _currentUserId != 'anonymous_user') {
        final key = 'chat_messages_${_currentUserId}_$_entityId';
        final List<dynamic> storedChat = storage.read<List>(key) ?? [];
        storedChat.add(callMsg);
        if (storedChat.length > 100) {
          storedChat.removeRange(0, storedChat.length - 100);
        }
        storage.write(key, storedChat);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _incomingSub?.cancel();
    _typingSub?.cancel();
    _callSignalSub?.cancel();
    _statusUpdateSub?.cancel();
    _typingTimer?.cancel();
    _recordTimer?.cancel();
    _messageController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    if (!_isUserChat || _currentUserId == 'anonymous_user') return;
    try {
      final storage = GetStorage();
      final key = 'chat_messages_${_currentUserId}_$_entityId';
      final storedMsgs = storage.read<List>(key);
      if (storedMsgs != null && mounted) {
        setState(() {
          _messages.clear();
          for (final rawMsg in storedMsgs) {
            final msg = Map<String, dynamic>.from(rawMsg);
            if (msg['time'] == 'Just now' || msg['time'] == null || msg['time'].toString().isEmpty) {
              msg['time'] = TimeUtils.formatMessageBubbleTime(msg['timestamp'] ?? msg['time']);
            }
            _messages.add(msg);
          }
        });
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('[Chat] _loadHistory error: $e');
    }
  }

  Map<String, dynamic> _msgFromPayload(Map<String, dynamic> msg,
      {required bool isMe}) {
    final content = msg['content'] as Map<String, dynamic>? ?? {};
    final encryptedPayload =
        content['encrypted_payload'] as String? ?? msg['encrypted_payload'] as String? ?? '';
    final displayText =
        encryptedPayload.isNotEmpty ? encryptedPayload : '...';

    final msgType = msg['message_type'] as String? ?? content['message_type'] as String? ?? 'text';

    final mediaUrl = msg['media_url'] as String? ?? content['media_url'] as String?;

    final timestamp =
        msg['created_at'] as String? ?? msg['timestamp'] as String?;
    final timeStr = TimeUtils.formatMessageBubbleTime(timestamp);

    final msgId = msg['message_id'] as String? ??
        msg['id'] as String? ??
        DateTime.now().millisecondsSinceEpoch.toString();

    return {
      'content': displayText,
      'is_me': isMe,
      'type': msgType,
      'mediaUrl': mediaUrl,
      'time': timeStr,
      'messageId': msgId,
    };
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

  void _sendMessage({
    String? text,
    String type = 'text',
    String? mediaPath,
    String? mediaUrl,
    String? fileName,
    int? fileSize,
  }) {
    final finalMsg = text?.trim() ?? '';
    if (finalMsg.isEmpty && mediaPath == null && mediaUrl == null) return;

    if (text != null) _messageController.clear();

    final msgId = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final timeStr = '$hh:$mm';

    final newMsg = {
      'content': finalMsg,
      'is_me': true,
      'type': type,
      'mediaPath': mediaPath,
      'mediaUrl': mediaUrl,
      'fileName': fileName,
      'fileSize': fileSize,
      'time': timeStr,
      'messageId': msgId,
      'timestamp': now.toIso8601String(),
      'delivery_status': 'pending',
      if (_replyTo != null) ...{
        'replyTo': {
          'messageId': _replyTo!.messageId,
          'senderName': _replyTo!.senderName,
          'content': _replyTo!.content,
        },
      },
    };

    setState(() {
      _messages.add(newMsg);
      _replyTo = null;
    });

    if (mediaPath != null && type != 'text') {
      _uploadStates[msgId] = _UploadState.uploading;
    }

    _scrollToBottom();

    // 1. Enqueue to OfflineSyncService (offline first)
    OfflineSyncService.to.enqueueOutgoingMessage(
      currentUserId: _currentUserId ?? '1',
      targetUserId: _entityId,
      messageData: newMsg,
    );

    // 2. Persist local storage
    _persistMessages();

    // 3. Update interacted list for Sangha inbox
    _updateInteractedList(type == 'text' ? finalMsg : '[$type]');

    // 4. Send via Phoenix socket if available
    if (_isUserChat && _currentUserId != 'anonymous_user' && _entityId.isNotEmpty) {
      if (_rtc.socketConnected.value == true) {
        _rtc.sendPrivateMessage(
          targetUserId: _entityId,
          encryptedPayload: mediaUrl ?? finalMsg,
          messageType: type,
          messageId: msgId,
        );
        OfflineSyncService.to.markMessageStatus(msgId, MessageDeliveryStatus.sent);
        newMsg['delivery_status'] = 'sent';
        _persistMessages();
      }
    }
  }

  void _updateInteractedList(String latestMsg) {
    if (_currentUserId == null || _currentUserId == 'anonymous_user') return;
    try {
      final storage = GetStorage();
      final listKey = 'chat_interacted_list_$_currentUserId';
      final List<dynamic> rawList = storage.read<List>(listKey) ?? [];
      final List<Map<String, dynamic>> interactedList =
          rawList.map((e) => Map<String, dynamic>.from(e)).toList();

      final existingIndex = interactedList
          .indexWhere((element) => element['entity_id']?.toString() == _entityId);
      final nowIso = DateTime.now().toIso8601String();
      final buddyData = {
        'entity_id': _entityId,
        'entity_type': 'buddy',
        'name': _entityName,
        'latest_message': latestMsg,
        'time_ago': nowIso,
        'timestamp': nowIso,
      };

      if (existingIndex != -1) {
        interactedList.removeAt(existingIndex);
      }
      interactedList.insert(0, buddyData);
      storage.write(listKey, interactedList);

      try {
        Get.find<SanghaController>().fetchFollowedEntities();
      } catch (_) {}
    } catch (e) {
      debugPrint('[Chat] Local save error: $e');
    }
  }

  Future<void> _uploadAndSend(String filePath, String mediaType) async {
    final msgId = DateTime.now().millisecondsSinceEpoch.toString();
    try {
      final result = await ApiService.to.uploadFile(filePath);
      final url = result['url'] as String?;
      if (url != null) {
        if (mounted) {
          setState(() => _uploadStates[msgId] = _UploadState.completed);
        }
        if (_isUserChat && _currentUserId != 'anonymous_user' && _entityId.isNotEmpty) {
          _rtc.sendPrivateMessage(
            targetUserId: _entityId,
            encryptedPayload: url,
            messageType: mediaType,
            messageId: msgId,
          );
        }
      }
    } catch (e) {
      debugPrint('[Chat] Upload failed: $e');
      if (mounted) {
        setState(() => _uploadStates[msgId] = _UploadState.failed);
      }
    }
  }

  Future<void> _retryUpload(Map<String, dynamic> msg) async {
    final mediaPath = msg['mediaPath'] as String?;
    final mediaType = msg['type'] as String? ?? 'image';
    if (mediaPath != null && File(mediaPath).existsSync()) {
      final msgId = msg['messageId'] as String? ?? '';
      setState(() => _uploadStates[msgId] = _UploadState.uploading);
      await _uploadAndSend(mediaPath, mediaType);
    }
  }

  // ── Audio Recording ──────────────────────────────────────────────

  Future<void> _startRecording() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      Get.snackbar('Microphone Required',
          'Please enable microphone access to record voice notes.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      _recordingFilePath = path;

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 44100,
          numChannels: 1,
          bitRate: 32000,
          autoGain: true,
          noiseSuppress: true,
          echoCancel: true,
        ),
        path: path,
      );

      setState(() {
        _isRecording = true;
        _isRecordingLocked = false;
        _cancelState = RecordingCancelState.none;
        _recordDuration = Duration.zero;
        _fingerPosition = null;
      });

      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!_isRecording) {
          _recordTimer?.cancel();
          return;
        }
        setState(() {
          _recordDuration += const Duration(seconds: 1);
        });
        // Auto-stop at 5 minutes
        if (_recordDuration.inSeconds >= 300) {
          _stopRecordingAndSend();
        }
      });

      HapticFeedback.mediumImpact();
    } catch (e) {
      debugPrint('[Chat] Start recording error: $e');
      Get.snackbar('Recording Error', 'Failed to start recording: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _stopRecordingAndSend() async {
    _recordTimer?.cancel();
    if (!_isRecording) return;

    String? path;
    try {
      path = await _audioRecorder.stop();
    } catch (e) {
      debugPrint('[Chat] Stop recording error: $e');
    }

    setState(() {
      _isRecording = false;
      _isRecordingLocked = false;
      _cancelState = RecordingCancelState.none;
    });

    if (path != null && File(path).existsSync()) {
      final durationStr =
          'Voice note (${_recordDuration.inMinutes}:${(_recordDuration.inSeconds % 60).toString().padLeft(2, '0')})';
      _sendMessage(type: 'audio', mediaPath: path, text: durationStr);
      _uploadAndSend(path, 'audio');
    }
  }

  Future<void> _cancelRecording() async {
    _recordTimer?.cancel();
    try {
      await _audioRecorder.stop();
    } catch (_) {}

    if (_recordingFilePath != null && File(_recordingFilePath!).existsSync()) {
      File(_recordingFilePath!).deleteSync();
    }

    setState(() {
      _isRecording = false;
      _isRecordingLocked = false;
      _cancelState = RecordingCancelState.none;
      _recordingFilePath = null;
    });
  }

  // ── Gesture Handling (Slide-to-Cancel) ─────────────────────────

  void _onLongPressStart(LongPressStartDetails details) {
    if (_messageController.text.trim().isNotEmpty) return;
    _startRecording();
  }

  void _onLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (!_isRecording) return;
    setState(() {
      _fingerPosition = details.localPosition;
      _cancelState = _evaluateZone(details.localPosition);
    });
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    if (!_isRecording || _isRecordingLocked) return;

    if (_cancelState == RecordingCancelState.cancelling) {
      _cancelRecording();
    } else {
      _isRecordingLocked = true;
      setState(() => _cancelState = RecordingCancelState.locked);
    }
  }

  RecordingCancelState _evaluateZone(Offset position) {
    final screenHeight = MediaQuery.of(context).size.height;

    // Cancel zone: left 80px of the screen
    if (position.dx < 80) {
      return RecordingCancelState.cancelling;
    }

    // Lock zone: top 60px of the screen, centered horizontally (±60px)
    if (position.dy < -screenHeight * 0.15 && position.dx.abs() < 60) {
      return RecordingCancelState.locked;
    }

    return RecordingCancelState.none;
  }

  // ── Emoji Reactions ────────────────────────────────────────────

  void _showEmojiPicker(int messageIndex) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              'React to message',
              style: DharmaTypography.bodyStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            EmojiReactionPicker(
              onReaction: (emoji) {
                Get.back();
                setState(() {
                  _messageReactions
                      .putIfAbsent(
                        _messages[messageIndex]['messageId'] as String? ?? '',
                        () => [],
                      )
                      .add({
                    'emoji': emoji,
                    'userId': _currentUserId ?? '',
                    'createdAt': DateTime.now().toIso8601String(),
                  });
                });
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Reply to Message ───────────────────────────────────────────

  void _setReplyTo(int messageIndex) {
    final msg = _messages[messageIndex];
    setState(() {
      _replyTo = ReplyTo(
        messageId: msg['messageId'] as String? ?? '',
        senderName: msg['is_me'] == true ? 'You' : (msg['senderName'] as String? ?? 'User'),
        content: msg['content'] as String? ?? '',
      );
    });
  }

  void _cancelReply() {
    setState(() => _replyTo = null);
  }

  // ── Camera / Video ─────────────────────────────────────────────

  Future<void> _pickImage(ImageSource source) async {
    final status = source == ImageSource.camera
        ? await Permission.camera.request()
        : await Permission.photos.request();

    if (status.isGranted) {
      try {
        final XFile? file = await _picker.pickImage(source: source);
        if (file != null) {
          _sendMessage(type: 'image', mediaPath: file.path);
          _uploadAndSend(file.path, 'image');
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to pick image: $e',
            snackPosition: SnackPosition.BOTTOM);
      }
    } else {
      Get.snackbar('Permission Denied',
          'Access to gallery/camera was denied.',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _pickVideoFromGallery() async {
    final status = await Permission.photos.request();
    if (status.isGranted) {
      try {
        final XFile? file =
            await _picker.pickVideo(source: ImageSource.gallery);
        if (file != null) {
          _sendMessage(type: 'video', mediaPath: file.path);
          _uploadAndSend(file.path, 'video');
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to pick video: $e',
            snackPosition: SnackPosition.BOTTOM);
      }
    } else {
      Get.snackbar('Permission Denied', 'Access to gallery was denied.',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _recordVideoFromCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      Get.snackbar('Permission Denied', 'Camera access required to record video.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    try {
      final XFile? file = await _picker.pickVideo(source: ImageSource.camera);
      if (file != null) {
        _sendMessage(type: 'video', mediaPath: file.path);
        _uploadAndSend(file.path, 'video');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to record video: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _startCall(bool isVideo) {
    Get.dialog(
      CallOverlayWidget(
        entityName: _entityName,
        entityId: _entityId,
        isVideo: isVideo,
        entityType: widget.entity['entity_type'] ?? 'user',
        role: CallRole.caller,
        onCallEnd: (duration) => _addCallLog(CallType.outgoing, duration),
      ),
      useSafeArea: false,
      barrierColor: Colors.black,
    );
  }

  // ── Attachment Sheet ───────────────────────────────────────────

  void _showAttachmentOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentButton(
                    Icons.insert_drive_file, 'Document', const Color(0xFF7F8C8D), () {
                  Get.back();
                  _pickOrAttachDocument();
                }),
                _buildAttachmentButton(Icons.camera_alt, 'Camera', const Color(0xFFE74C3C),
                    () {
                  Get.back();
                  _pickImage(ImageSource.camera);
                }),
                _buildAttachmentButton(
                    Icons.photo_library, 'Gallery', const Color(0xFF9B59B6), () {
                  Get.back();
                  _pickImage(ImageSource.gallery);
                }),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentButton(
                    Icons.videocam, 'Camcorder', const Color(0xFFE91E63), () {
                  Get.back();
                  _recordVideoFromCamera();
                }),
                _buildAttachmentButton(Icons.video_library, 'Video', const Color(0xFF2ECC71),
                    () {
                  Get.back();
                  _pickVideoFromGallery();
                }),
                _buildAttachmentButton(
                    Icons.person, 'Contact', const Color(0xFF3498DB), () {}),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _pickOrAttachDocument() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Text(
              'Attach Document',
              style: DharmaTypography.h3(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.governmentBlue),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.picture_as_pdf, color: AppColors.error, size: 24),
              ),
              title: Text('Bhagavad_Gita_Chapter_12.pdf', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text('PDF · 1.4 MB', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
              onTap: () {
                Get.back();
                _sendMessage(
                  type: 'document',
                  text: 'Bhagavad_Gita_Chapter_12.pdf',
                  fileName: 'Bhagavad_Gita_Chapter_12.pdf',
                  fileSize: 1420000,
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.picture_as_pdf, color: AppColors.error, size: 24),
              ),
              title: Text('Daily_Puja_Vidhi_Guide.pdf', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text('PDF · 2.8 MB', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
              onTap: () {
                Get.back();
                _sendMessage(
                  type: 'document',
                  text: 'Daily_Puja_Vidhi_Guide.pdf',
                  fileName: 'Daily_Puja_Vidhi_Guide.pdf',
                  fileSize: 2840000,
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.photo_library, color: AppColors.governmentBlue, size: 24),
              ),
              title: Text('Pick Media as Document', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text('Attach from gallery or files', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentButton(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: color,
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: DharmaTypography.caption(
                  fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceLight,
      appBar: AppBar(
        backgroundColor: AppColors.governmentBlue,
        elevation: 0,
        leadingWidth: _isSearching ? 48 : 72,
        leading: _isSearching
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => setState(() {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                }),
              )
            : InkWell(
                onTap: () => Get.back(),
                child: Row(
                  children: [
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_back, color: Colors.white),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () =>
                          Get.to(() => ConnectionProfileView(entity: widget.entity)),
                      child: const CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: DharmaTypography.bodyStyle(color: Colors.white, fontSize: 16),
                cursorColor: AppColors.templeGold,
                decoration: InputDecoration(
                  hintText: 'search_chat'.tr,
                  hintStyle: DharmaTypography.bodyStyle(color: Colors.white60, fontSize: 15),
                  border: InputBorder.none,
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                  });
                },
              )
            : GestureDetector(
                onTap: () =>
                    Get.to(() => ConnectionProfileView(entity: widget.entity)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _entityName,
                            overflow: TextOverflow.ellipsis,
                            style: DharmaTypography.heading(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                text: _entityName),
                          ),
                        ),
                        if (_isInstitutional)
                          const Padding(
                            padding: EdgeInsets.only(left: 4.0),
                            child: Icon(Icons.verified, color: AppColors.templeGold, size: 16),
                          ),
                      ],
                    ),
                    Obx(() {
                      final isTyping = _rtc.typingIndicators[_entityId] == true;
                      if (_isConsultation) {
                        return Text(
                          isTyping ? 'typing...' : 'active_consultation'.trParams({'time': '15:00'}),
                          style: DharmaTypography.caption(color: AppColors.templeGold, fontSize: 11),
                        );
                      }
                      if (_isInstitutional) {
                        return Text(
                          isTyping ? 'typing...' : 'verified_organization'.tr,
                          style: DharmaTypography.caption(color: Colors.white70, fontSize: 11),
                        );
                      }
                      return Text(
                        isTyping ? 'typing...' : 'online',
                        style: DharmaTypography.caption(
                            color: Colors.white70, fontSize: 11),
                      );
                    }),
                  ],
                ),
              ),
        actions: _isSearching
            ? [
                if (_searchQuery.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => setState(() {
                      _searchQuery = '';
                      _searchController.clear();
                    }),
                  ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.white),
                  onPressed: () => setState(() => _isSearching = true),
                ),
                if (_isUserChat)
                  IconButton(
                    icon: const Icon(Icons.record_voice_over, color: Colors.white),
                    tooltip: 'voice_channel'.tr,
                    onPressed: () {
                      Get.snackbar('voice_channel'.tr, 'Connecting to walkie-talkie channel...', snackPosition: SnackPosition.BOTTOM);
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.videocam, color: Colors.white),
                  onPressed: () => _startCall(true),
                ),
                IconButton(
                  icon: const Icon(Icons.call, color: Colors.white),
                  onPressed: () => _startCall(false),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (val) {
                    if (val == 'view_profile') {
                      Get.to(() => ConnectionProfileView(entity: widget.entity));
                    } else if (val == 'search_chat') {
                      setState(() {
                        _isSearching = true;
                      });
                    } else if (val == 'mute') {
                      ApiService.to
                          .muteEntity(_currentUserId ?? '', 'user', _entityId);
                      Get.snackbar('Mute', 'Notifications muted',
                          snackPosition: SnackPosition.BOTTOM);
                    } else if (val == 'clear') {
                      setState(() {
                        _messages.clear();
                        _persistMessages();
                      });
                      Get.snackbar('Clear', 'Chat cleared',
                          snackPosition: SnackPosition.BOTTOM);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                        value: 'view_profile', child: Text('view_profile'.tr)),
                    PopupMenuItem(
                        value: 'search_chat', child: Text('search_chat'.tr)),
                    PopupMenuItem(
                        value: 'mute', child: Text('mute_notifications'.tr)),
                    PopupMenuItem(
                        value: 'disappearing_messages', child: Text('disappearing_messages'.tr)),
                    PopupMenuItem(
                        value: 'wallpaper_and_sound', child: Text('wallpaper_and_sound'.tr)),
                    PopupMenuItem(
                        value: 'report_block', child: Text('report_block'.tr)),
                    PopupMenuItem(
                        value: 'export_chat', child: Text('export_chat'.tr)),
                    PopupMenuItem(
                        value: 'clear', child: Text('clear_chat'.tr)),
                  ],
                ),
              ],
      ),
      body: Column(
        children: [
          // E2EE Indicator
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.blueLight,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.blueBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.lock, size: 14, color: AppColors.textTertiary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'end_to_end_encrypted'.tr,
                    style: DharmaTypography.caption(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: _searchQuery.isNotEmpty && _displayedMessages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 48, color: AppColors.textDisabled),
                        const SizedBox(height: 12),
                        Text(
                          'No messages found for "$_searchQuery"',
                          style: DharmaTypography.caption(
                              fontSize: 14, color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: _displayedMessages.length,
                    itemBuilder: (context, i) {
                      final msg = _displayedMessages[i];
                      final isMe = msg['is_me'] == true;
                      final msgId = msg['messageId'] as String? ?? '';
                      final reactions = _messageReactions[msgId] ?? [];
                      final replyTo = msg['replyTo'] as Map<String, dynamic>?;

                      final currentTimestamp = msg['timestamp'] ?? msg['time'];
                      final currentDate = TimeUtils.parseToDateTime(currentTimestamp);

                      bool showDateSeparator = false;
                      String dateSeparatorText = '';

                      if (currentDate != null) {
                        if (i == 0) {
                          showDateSeparator = true;
                          dateSeparatorText = TimeUtils.formatDateSeparator(currentDate);
                        } else {
                          final prevMsg = _displayedMessages[i - 1];
                          final prevTimestamp = prevMsg['timestamp'] ?? prevMsg['time'];
                          final prevDate = TimeUtils.parseToDateTime(prevTimestamp);
                          if (prevDate == null ||
                              prevDate.year != currentDate.year ||
                              prevDate.month != currentDate.month ||
                              prevDate.day != currentDate.day) {
                            showDateSeparator = true;
                            dateSeparatorText = TimeUtils.formatDateSeparator(currentDate);
                          }
                        }
                      }

                      final bubble = _buildMessageBubble(
                        msg: msg,
                        isMe: isMe,
                        index: i,
                        reactions: reactions,
                        replyTo: replyTo,
                      );

                      if (showDateSeparator && dateSeparatorText.isNotEmpty) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildDateSeparator(dateSeparatorText),
                            bubble,
                          ],
                        );
                      }

                      return bubble;
                    },
                  ),
          ),

          // Recording overlay (shown when recording)
          if (_isRecording)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: RecordingOverlayWidget(
                key: _recordingOverlayKey,
                duration: _recordDuration,
                fingerPosition: _fingerPosition,
                cancelState: _cancelState,
                maxWidth: double.infinity,
                isLocked: _isRecordingLocked,
              ),
            ),

          // Reply preview bar
          if (_replyTo != null)
            ReplyPreviewBar(
              senderName: _replyTo!.senderName,
              content: _replyTo!.content,
              onCancel: _cancelReply,
            ),

          // Message input bar
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildDateSeparator(String text) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border.withOpacity(0.6),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          text,
          style: DharmaTypography.caption(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble({
    required Map<String, dynamic> msg,
    required bool isMe,
    required int index,
    required List<Map<String, dynamic>> reactions,
    required Map<String, dynamic>? replyTo,
  }) {
    if (msg['type'] == 'call') {
      return CallEventRow(msg: msg);
    }

    return GestureDetector(
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _showMessageActions(index);
      },
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              constraints: BoxConstraints(
                  maxWidth: 280),
              decoration: BoxDecoration(
                color: isMe
                    ? AppColors.governmentBlue.withOpacity(0.1)
                    : AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: isMe
                      ? AppColors.governmentBlue.withOpacity(0.15)
                      : AppColors.border.withOpacity(0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (replyTo != null)
                    ChatReplyPreview(replyTo: replyTo, isMe: isMe),
                  _buildMessageContent(msg, isMe),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_starredMessageIds.contains(msg['messageId'])) ...[
                        const Icon(Icons.star, size: 11, color: AppColors.templeGold),
                        const SizedBox(width: 3),
                      ],
                      Text(
                        TimeUtils.formatMessageBubbleTime(msg['time'] ?? msg['timestamp']),
                        style: DharmaTypography.caption(
                            fontSize: 9.5,
                            color: isMe
                                ? AppColors.textTertiary
                                : AppColors.textTertiary),
                      ),
                      if (isMe && msg['type'] != 'text') ...[
                        const SizedBox(width: 4),
                        _buildUploadIndicator(msg),
                      ],
                      if (isMe) ...[
                        const SizedBox(width: 3),
                        _buildDeliveryStatus(msg),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Reactions
            if (reactions.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(
                  top: -8,
                  right: isMe ? 8 : 0,
                  left: isMe ? 0 : 8,
                ),
                child: ReactionDisplay(
                  reactions: reactions,
                  isMe: isMe,
                ),
              ),
          ],
        ),
      ),
    );
  }



  Widget _buildDeliveryStatus(Map<String, dynamic> msg) {
    final status = msg['delivery_status']?.toString() ?? 'sent';
    switch (status) {
      case 'pending':
        return const Icon(Icons.access_time, size: 11, color: AppColors.textTertiary);
      case 'sent':
        return const Icon(Icons.check, size: 12, color: AppColors.textTertiary);
      case 'delivered':
        return const Icon(Icons.done_all, size: 13, color: AppColors.textTertiary);
      case 'read':
        return const Icon(Icons.done_all, size: 13, color: AppColors.templeGold);
      default:
        return const Icon(Icons.check, size: 12, color: AppColors.textTertiary);
    }
  }

  void _showMessageActions(int index) {
    final msg = _displayedMessages[index];
    final msgId = msg['messageId'] as String? ?? '';
    final isMe = msg['is_me'] == true;
    final isStarred = _starredMessageIds.contains(msgId);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxxxl)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _actionTile(
              icon: Icons.reply,
              label: 'Reply',
              color: AppColors.governmentBlue,
              onTap: () {
                Get.back();
                final actualIdx = _messages.indexWhere((m) => m['messageId'] == msgId);
                if (actualIdx != -1) _setReplyTo(actualIdx);
              },
            ),
            const Divider(height: 1),
            _actionTile(
              icon: Icons.emoji_emotions_outlined,
              label: 'React',
              color: AppColors.templeGold,
              onTap: () {
                Get.back();
                final actualIdx = _messages.indexWhere((m) => m['messageId'] == msgId);
                if (actualIdx != -1) _showEmojiPicker(actualIdx);
              },
            ),
            const Divider(height: 1),
            _actionTile(
              icon: isStarred ? Icons.star : Icons.star_border,
              label: isStarred ? 'Unstar' : 'Star',
              color: AppColors.templeGold,
              onTap: () {
                Get.back();
                setState(() {
                  if (isStarred) {
                    _starredMessageIds.remove(msgId);
                  } else {
                    _starredMessageIds.add(msgId);
                  }
                  _saveStarredMessages();
                });
              },
            ),
            const Divider(height: 1),
            _actionTile(
              icon: Icons.info_outline,
              label: 'Message Info',
              color: AppColors.governmentBlue,
              onTap: () {
                Get.back();
                _showMessageInfoDialog(msg);
              },
            ),
            const Divider(height: 1),
            _actionTile(
              icon: Icons.copy_rounded,
              label: 'Copy',
              color: AppColors.textSecondary,
              onTap: () {
                Get.back();
                final content = msg['content'] as String? ?? '';
                Clipboard.setData(ClipboardData(text: content));
                Get.snackbar('Copied', 'Message copied to clipboard',
                    snackPosition: SnackPosition.BOTTOM);
              },
            ),
            const Divider(height: 1),
            _actionTile(
              icon: Icons.delete_outline,
              label: 'Delete',
              color: AppColors.error,
              onTap: () {
                Get.back();
                _confirmDeleteMessage(msgId, isMe);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showMessageInfoDialog(Map<String, dynamic> msg) {
    final status = msg['delivery_status']?.toString() ?? 'sent';
    final time = TimeUtils.formatMessageBubbleTime(msg['time'] ?? msg['timestamp']);
    final isMe = msg['is_me'] == true;

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.governmentBlue, size: 22),
            const SizedBox(width: 8),
            Text('Message Info', style: DharmaTypography.h3(fontSize: 18, color: AppColors.governmentBlue)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border.withOpacity(0.4)),
              ),
              child: Text(
                msg['content']?.toString() ?? '',
                style: DharmaTypography.bodyStyle(fontSize: 13, color: AppColors.textPrimary),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 16),
            if (isMe) ...[
              _buildInfoRow(Icons.done_all, 'Read', status == 'read' ? 'Today, $time' : '—', AppColors.templeGold),
              const SizedBox(height: 10),
              _buildInfoRow(Icons.done_all, 'Delivered', (status == 'delivered' || status == 'read') ? 'Today, $time' : '—', AppColors.textTertiary),
              const SizedBox(height: 10),
              _buildInfoRow(Icons.check, 'Sent', 'Today, $time', AppColors.textTertiary),
              const SizedBox(height: 10),
            ],
            _buildInfoRow(Icons.lock_outline, 'End-to-End Encrypted', 'Yes · 256-bit Secure', AppColors.success),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK', style: DharmaTypography.bodyStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color iconColor) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 8),
        Text(label, style: DharmaTypography.bodyStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value, style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
      ],
    );
  }

  void _confirmDeleteMessage(String msgId, bool isMe) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Message?', style: DharmaTypography.title(fontSize: 18, color: AppColors.error)),
        content: Text('Are you sure you want to delete this message?',
            style: DharmaTypography.bodyStyle(fontSize: 14, color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: DharmaTypography.bodyStyle(color: AppColors.textTertiary)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              setState(() {
                _messages.removeWhere((m) => m['messageId'] == msgId);
                _starredMessageIds.remove(msgId);
                _persistMessages();
                _saveStarredMessages();
              });
            },
            child: Text('Delete for Me', style: DharmaTypography.bodyStyle(color: AppColors.governmentBlue)),
          ),
          if (isMe)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Get.back();
                setState(() {
                  final idx = _messages.indexWhere((m) => m['messageId'] == msgId);
                  if (idx != -1) {
                    _messages[idx]['content'] = '🚫 This message was deleted';
                    _messages[idx]['type'] = 'deleted';
                    _persistMessages();
                  }
                });
              },
              child: const Text('Delete for Everyone', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        label,
        style: DharmaTypography.bodyStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      minLeadingWidth: 32,
    );
  }

  Widget _buildMessageContent(Map<String, dynamic> msg, bool isMe) {
    final type = msg['type'] as String? ?? 'text';
    final content = msg['content'] as String? ?? '';
    final mediaPath = msg['mediaPath'] as String?;
    final mediaUrl = msg['mediaUrl'] as String?;

    switch (type) {
      case 'text':
        return DharmaMarkdown(
          text: content,
          baseStyle: DharmaTypography.bodyStyle(
            fontSize: 14.5,
            color: isMe ? AppColors.textPrimary : Colors.black87,
          ),
        );

      case 'image':
        return _buildImageContent(mediaPath, mediaUrl);

      case 'video':
        return _buildVideoContent(mediaPath, mediaUrl, msg);

      case 'audio':
        return _buildAudioContent(mediaPath, mediaUrl, content);

      case 'document':
        return _buildDocumentContent(msg, isMe);

      default:
        return DharmaMarkdown(
          text: content,
          baseStyle: DharmaTypography.bodyStyle(
            fontSize: 14.5,
            color: isMe ? AppColors.textPrimary : Colors.black87,
          ),
        );
    }
  }

  Widget _buildDocumentContent(Map<String, dynamic> msg, bool isMe) {
    final fileName = msg['fileName'] as String? ?? 'Sacred_Document.pdf';
    final fileSize = msg['fileSize'] as int? ?? 1420000;
    final sizeStr = fileSize > 1000000
        ? '${(fileSize / 1000000).toStringAsFixed(1)} MB'
        : '${(fileSize / 1000).round()} KB';
    final ext = fileName.split('.').last.toUpperCase();

    return Container(
      width: 240,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isMe ? Colors.white.withOpacity(0.6) : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ext == 'PDF'
                  ? AppColors.error.withOpacity(0.1)
                  : AppColors.governmentBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(
                ext == 'PDF' ? Icons.picture_as_pdf : Icons.insert_drive_file,
                color: ext == 'PDF' ? AppColors.error : AppColors.governmentBlue,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: DharmaTypography.bodyStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '$ext · $sizeStr',
                  style: DharmaTypography.caption(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_downward, size: 18, color: AppColors.governmentBlue),
            onPressed: () {
              Get.snackbar(
                'Document',
                'Opening $fileName...',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildImageContent(String? mediaPath, String? mediaUrl) {
    Widget imageWidget;

    if (mediaPath != null && File(mediaPath).existsSync()) {
      imageWidget = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(File(mediaPath), fit: BoxFit.cover),
      );
    } else {
      imageWidget = const Icon(Icons.image, size: 80, color: Colors.grey);
    }

    return GestureDetector(
      onTap: () => _previewMedia(mediaPath, mediaUrl),
      child: imageWidget,
    );
  }

  Widget _buildVideoContent(String? mediaPath, String? mediaUrl, [Map<String, dynamic>? msg]) {
    final hasLocal = mediaPath != null && File(mediaPath).existsSync();
    final fileSize = hasLocal ? File(mediaPath).lengthSync() : (msg?['fileSize'] as int? ?? 5200000);
    final sizeMb = (fileSize / (1024 * 1024)).toStringAsFixed(1);

    return GestureDetector(
      onTap: () => _previewVideo(mediaPath, mediaUrl),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 220,
          height: 140,
          color: Colors.black87,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasLocal)
                Image.file(File(mediaPath), fit: BoxFit.cover, errorBuilder: (_, __, ___) => _videoPlaceholder())
              else
                _videoPlaceholder(),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.2), Colors.black.withOpacity(0.6)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Center(
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.play_arrow, color: AppColors.governmentBlue, size: 28),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.videocam, size: 12, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'Video',
                        style: DharmaTypography.caption(fontSize: 10, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.64),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$sizeMb MB',
                    style: DharmaTypography.caption(fontSize: 10, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _previewVideo(String? mediaPath, String? mediaUrl) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.play_circle_outline, size: 72, color: Colors.white70),
                    const SizedBox(height: 16),
                    Text(
                      'Playing Sacred Video',
                      style: DharmaTypography.title(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      mediaPath != null ? mediaPath.split('/').last : 'Stream video',
                      style: DharmaTypography.caption(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 40,
              left: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
      useSafeArea: false,
      barrierColor: Colors.black,
    );
  }

  Widget _videoPlaceholder() {
    return Container(
      width: 200,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(8),
      ),
      child:
          const Center(child: Icon(Icons.videocam, size: 40, color: Colors.grey)),
    );
  }

  Widget _buildAudioContent(
      String? mediaPath, String? mediaUrl, String content) {
    final source = mediaPath ?? mediaUrl;
    if (source != null) {
      return AudioPlayerWidget(
        audioUrl: source,
        isLocal: mediaPath != null,
      );
    }
    // Fallback: show the text content (e.g. "Voice note (0:12)")
    return Row(
      children: [
        const Icon(Icons.audiotrack, color: Colors.green, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(content,
              style:
                  DharmaTypography.bodyStyle(fontSize: 13, color: Colors.black87)),
        ),
      ],
    );
  }

  Widget _buildUploadIndicator(Map<String, dynamic> msg) {
    final msgId = msg['messageId'] as String? ?? '';
    final state = _uploadStates[msgId] ?? _UploadState.completed;

    switch (state) {
      case _UploadState.uploading:
        return const SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(strokeWidth: 1.5),
        );
      case _UploadState.failed:
        return GestureDetector(
          onTap: () => _retryUpload(msg),
          child: const Icon(Icons.error_outline, color: Colors.red, size: 14),
        );
      case _UploadState.completed:
      case _UploadState.pending:
        return const Icon(Icons.check, size: 12, color: Colors.black45);
    }
  }

  void _previewMedia(String? mediaPath, String? mediaUrl) {
    final source = mediaPath ?? mediaUrl;
    if (source == null) {
      Get.snackbar('Error', 'Media not available',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (mediaPath != null && File(mediaPath).existsSync()) {
      Get.dialog(
        InteractiveViewer(
          child: Center(
            child: Image.file(File(mediaPath), fit: BoxFit.contain),
          ),
        ),
        useSafeArea: false,
        barrierColor: Colors.black,
      );
    } else if (mediaUrl != null && mediaUrl.startsWith('http')) {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        useSafeArea: false,
        barrierColor: Colors.black,
      );
    }
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.attach_file,
                  color: AppColors.governmentBlue),
              onPressed:
                  _isRecordingLocked ? _stopRecordingAndSend : _showAttachmentOptions,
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
                    hintText: _isRecording
                        ? (_isRecordingLocked
                            ? 'recording_locked'.tr
                            : 'recording_voice_note'.tr)
                        : 'type_a_message'.tr,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  style: DharmaTypography.bodyStyle(fontSize: 15),
                  onChanged: (_) {
                    setState(() {});
                    if (_isUserChat && _entityId.isNotEmpty) {
                      if (!_isTyping) {
                        _isTyping = true;
                        _rtc.sendTypingIndicator(_entityId);
                      }
                      _typingTimer?.cancel();
                      _typingTimer = Timer(const Duration(seconds: 2), () {
                        _isTyping = false;
                        _rtc.sendTypingStopped(_entityId);
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onLongPressStart: _onLongPressStart,
              onLongPressMoveUpdate: _onLongPressMoveUpdate,
              onLongPressEnd: _onLongPressEnd,
              onTapUp: (_) {
                if (_isRecordingLocked) {
                  _stopRecordingAndSend();
                } else if (!_isRecording) {
                  _sendMessage(text: _messageController.text);
                }
              },
              child: CircleAvatar(
                radius: 22,
                backgroundColor: _isRecording
                    ? (_isRecordingLocked ? Colors.green : Colors.red)
                    : AppColors.governmentBlue,
                child: Icon(
                  _isRecording
                      ? (_isRecordingLocked ? Icons.stop : Icons.mic)
                      : (_messageController.text.trim().isEmpty
                          ? Icons.mic
                          : Icons.send),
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

class ChatReplyPreview extends StatelessWidget {
  final Map<String, dynamic> replyTo;
  final bool isMe;

  const ChatReplyPreview({
    super.key,
    required this.replyTo,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isMe
            ? AppColors.governmentBlue.withOpacity(0.05)
            : AppColors.searchBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border(
          left: BorderSide(
            color: isMe
                ? AppColors.governmentBlue
                : AppColors.templeGold,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyTo['senderName'] as String? ?? '',
            style: DharmaTypography.caption(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isMe
                  ? AppColors.governmentBlue
                  : AppColors.templeGold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            replyTo['content'] as String? ?? '',
            style: DharmaTypography.caption(
              fontSize: 12,
              color: AppColors.textTertiary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class CallEventRow extends StatelessWidget {
  final Map<String, dynamic> msg;
  const CallEventRow({super.key, required this.msg});

  @override
  Widget build(BuildContext context) {
    final isMissed = msg['content'].toString().contains('Missed');
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isMissed ? Colors.red.shade50 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isMissed ? Colors.red.shade100 : Colors.grey.shade200,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isMissed
                  ? Icons.call_missed
                  : (msg['is_me'] == true ? Icons.call_made : Icons.call_received),
              size: 14,
              color: isMissed ? Colors.red : Colors.grey.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              msg['content'] as String? ?? '',
              style: DharmaTypography.caption(
                fontSize: 12,
                color: isMissed ? Colors.red.shade700 : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
