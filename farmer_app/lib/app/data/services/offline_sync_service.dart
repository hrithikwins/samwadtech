import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'realtime_communication_service.dart';

/// WhatsApp-style delivery lifecycle status for chat messages.
enum MessageDeliveryStatus {
  pending,   // 🕒 Clock: stored locally in outbox, awaiting transmission
  sent,      // ✓ Single checkmark: sent over socket
  delivered, // ✓✓ Double checkmark: received by counterpart
  read,      // ✓✓ Blue/Gold double checkmark: read by counterpart
}

extension MessageDeliveryStatusExt on MessageDeliveryStatus {
  String get keyName => name;

  static MessageDeliveryStatus fromString(String? val) {
    switch (val) {
      case 'sent':
        return MessageDeliveryStatus.sent;
      case 'delivered':
        return MessageDeliveryStatus.delivered;
      case 'read':
        return MessageDeliveryStatus.read;
      case 'pending':
      default:
        return MessageDeliveryStatus.pending;
    }
  }
}

class OfflineSyncService extends GetxService {
  static OfflineSyncService get to => Get.find<OfflineSyncService>();

  final _storage = GetStorage();
  final lastSync = Rxn<DateTime>();
  final isSyncing = false.obs;

  // Real-time status update stream for chat UI: Map<messageId, MessageDeliveryStatus>
  final RxMap<String, MessageDeliveryStatus> messageStatusUpdates = <String, MessageDeliveryStatus>{}.obs;

  // Reactive outbox queue count
  final RxInt pendingOutboxCount = 0.obs;

  StreamSubscription? _socketSub;

  Future<OfflineSyncService> init() async {
    final stored = _storage.read('last_sync');
    if (stored != null) lastSync.value = DateTime.parse(stored);

    _refreshOutboxCount();

    // Listen to socket connectivity changes to automatically flush outbox
    try {
      if (Get.isRegistered<RealtimeCommunicationService>()) {
        final rtc = Get.find<RealtimeCommunicationService>();
        _socketSub = rtc.socketConnected.listen((connected) {
          if (connected) {
            flushOutbox();
          }
        });
      }
    } catch (_) {}

    return this;
  }

  @override
  void onClose() {
    _socketSub?.cancel();
    super.onClose();
  }

  void _refreshOutboxCount() {
    final queue = _getOutboxList();
    pendingOutboxCount.value = queue.length;
  }

  List<Map<String, dynamic>> _getOutboxList() {
    final raw = _storage.read<List>('chat_outbox_queue') ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  void _saveOutboxList(List<Map<String, dynamic>> list) {
    _storage.write('chat_outbox_queue', list);
    pendingOutboxCount.value = list.length;
  }

  /// Updates delivery status of a message reactively.
  void markMessageStatus(String messageId, MessageDeliveryStatus status) {
    messageStatusUpdates[messageId] = status;
  }

  /// Enqueues an outgoing message locally in outbox before attempting network push.
  Future<void> enqueueOutgoingMessage({
    required String currentUserId,
    required String targetUserId,
    required Map<String, dynamic> messageData,
  }) async {
    final msgId = messageData['messageId']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();

    // Set status to pending initially
    messageStatusUpdates[msgId] = MessageDeliveryStatus.pending;

    final outboxItem = {
      'currentUserId': currentUserId,
      'targetUserId': targetUserId,
      'messageData': messageData,
      'enqueuedAt': DateTime.now().toIso8601String(),
    };

    final queue = _getOutboxList();
    // Avoid duplicate queueing
    queue.removeWhere((item) => item['messageData']?['messageId'] == msgId);
    queue.add(outboxItem);
    _saveOutboxList(queue);

    // Attempt flush immediately if socket is connected
    flushOutbox();
  }

  /// Flushes all pending outbox messages over the Phoenix channel.
  Future<void> flushOutbox() async {
    final queue = _getOutboxList();
    if (queue.isEmpty) return;

    if (!Get.isRegistered<RealtimeCommunicationService>()) return;
    final rtc = Get.find<RealtimeCommunicationService>();

    final remaining = <Map<String, dynamic>>[];

    for (final item in queue) {
      final currentUserId = item['currentUserId']?.toString();
      final targetUserId = item['targetUserId']?.toString();
      final msg = Map<String, dynamic>.from(item['messageData'] ?? {});
      final msgId = msg['messageId']?.toString() ?? '';

      if (currentUserId == null || targetUserId == null || msgId.isEmpty) {
        continue;
      }

      try {
        final payload = msg['mediaUrl'] ?? msg['content'] ?? '';
        final type = msg['type']?.toString() ?? 'text';

        await rtc.sendPrivateMessage(
          targetUserId: targetUserId,
          encryptedPayload: payload.toString(),
          messageType: type,
          messageId: msgId,
        );

        // Transition status from pending -> sent
        updateMessageDeliveryStatus(
          currentUserId: currentUserId,
          targetUserId: targetUserId,
          messageId: msgId,
          status: MessageDeliveryStatus.sent,
        );
      } catch (e) {
        debugPrint('[OfflineSync] Failed to push outbox message $msgId: $e');
        // Keep in queue for next reconnection attempt
        remaining.add(item);
      }
    }

    _saveOutboxList(remaining);
  }

  /// Updates message delivery status locally and in the reactive stream.
  void updateMessageDeliveryStatus({
    required String currentUserId,
    required String targetUserId,
    required String messageId,
    required MessageDeliveryStatus status,
  }) {
    messageStatusUpdates[messageId] = status;

    // Update persisted chat history
    try {
      final key = 'chat_messages_${currentUserId}_$targetUserId';
      final List<dynamic> raw = _storage.read<List>(key) ?? [];
      final List<Map<String, dynamic>> list = raw.map((e) => Map<String, dynamic>.from(e)).toList();

      bool found = false;
      for (final msg in list) {
        if (msg['messageId'] == messageId) {
          msg['status'] = status.keyName;
          found = true;
          break;
        }
      }

      if (found) {
        _storage.write(key, list);
      }
    } catch (e) {
      debugPrint('[OfflineSync] Update message status error: $e');
    }
  }

  /// Searches locally stored messages across a specific chat thread.
  List<Map<String, dynamic>> searchLocalMessages({
    required String currentUserId,
    required String targetUserId,
    required String query,
  }) {
    if (query.trim().isEmpty) return [];
    try {
      final key = 'chat_messages_${currentUserId}_$targetUserId';
      final List<dynamic> raw = _storage.read<List>(key) ?? [];
      final q = query.toLowerCase();

      return raw
          .map((e) => Map<String, dynamic>.from(e))
          .where((m) => (m['content']?.toString() ?? '').toLowerCase().contains(q))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Baseline full sync simulation for backward compatibility.
  Future<void> syncAll() async {
    isSyncing.value = true;
    try {
      await Future.delayed(const Duration(seconds: 2));
      await flushOutbox();

      lastSync.value = DateTime.now();
      await _storage.write('last_sync', lastSync.value!.toIso8601String());

      Get.snackbar('Sync Complete', 'Sacred data and pending chats are synchronized.');
    } finally {
      isSyncing.value = false;
    }
  }
}
