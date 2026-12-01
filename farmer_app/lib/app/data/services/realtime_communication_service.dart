import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../data/services/secure_config.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/sangha/controllers/sangha_controller.dart';
import '../../modules/sacred/controllers/sacred_controller.dart';
import '../../core/utils/time_utils.dart';
import '../../core/constants/dharma_roles.dart';
import 'sacred_time_service.dart';

/// A pushRequest that was queued because the WebSocket was disconnected.
/// Replayed on reconnect, failed on permanent close.
class _QueuedRequest {
  final String topic;
  final String event;
  final Map<String, dynamic> payload;
  final Completer<Map<String, dynamic>> completer;
  final DateTime createdAt;

  _QueuedRequest({
    required this.topic,
    required this.event,
    required this.payload,
    required this.completer,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class RealtimeCommunicationService extends GetxService {
  static RealtimeCommunicationService get to => Get.find();

  WebSocket? _webSocket;
  StreamSubscription? _socketSubscription;
  Timer? _heartbeatTimer;
  int _ref = 0;
  
  // Track joined channel topics to automatically rejoin them on reconnect
  final Set<String> _joinedTopics = {};
  final Map<String, Map<String, dynamic>> _topicJoinPayloads = {};

  // Phoenix join ref per topic — required for channel pushes after phx_join
  final Map<String, String> _topicJoinRefs = {};
  
  // Pending request completers map for Request-Reply over WebSockets
  final Map<String, Completer<Map<String, dynamic>>> _pendingRequests = {};

  final RxMap<String, dynamic> presenceData = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> activeVoiceRooms = <Map<String, dynamic>>[].obs;
  final RxMap<int, String> sacredTimeStatus = <int, String>{}.obs;
  final RxBool isMuted = false.obs;
  final RxBool isDeafened = false.obs;
  final RxnString currentLearningChannel = RxnString();
  final RxnString currentSanghaChannel = RxnString();
  final RxList<String> activeSpeakers = <String>[].obs;
  final RxList<Map<String, dynamic>> fadingBubbles = <Map<String, dynamic>>[].obs;
  final RxString currentRoute = ''.obs;
  final RxInt currentNavIndex = 0.obs;
  final RxBool privacyMode = false.obs;
  final RxBool gpsEnabled = true.obs;

  final Rxn<Map<String, dynamic>> lastIntroductionEvent = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> lastUserNotificationEvent = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> lastInstitutionEvent = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> lastConsultEvent = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> lastInstTopicEvent = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> lastCharchaEvent = Rxn<Map<String, dynamic>>();

  // Unified World Clock, Rituals, Events & WatchParty WebRTC Signaling
  final RxString activeWorldCity = 'vrindavan'.obs;
  final RxMap<String, dynamic> worldClock = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> cityRitualState = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> worldEvents = <Map<String, dynamic>>[].obs;
  final Rxn<Map<String, dynamic>> latestWorldEvent = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> lastPilgrimInteract = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> lastDutyCheckin = Rxn<Map<String, dynamic>>();
  final Rxn<Map<String, dynamic>> lastWatchPartySignal = Rxn<Map<String, dynamic>>();
  @visibleForTesting
  final List<Map<String, dynamic>> outgoingLocationLog = <Map<String, dynamic>>[];

  final RxMap<String, dynamic> learningPresenceData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> sanghaPresenceData = <String, dynamic>{}.obs;
  final RxMap<String, Map<String, dynamic>> voiceChannelPresences = <String, Map<String, dynamic>>{}.obs;

  void joinLearningVoiceChannel(String channelId) {
    final prev = currentLearningChannel.value;
    if (prev != null) {
      leaveChannel('learning_voice:$prev');
    }
    currentLearningChannel.value = channelId;
    final isPrivacy = Get.isRegistered<SacredController>() && Get.find<SacredController>().isPrivacyMode.value;
    joinChannel('learning_voice:$channelId', {'privacy_mode': isPrivacy});
  }

  void leaveLearningVoiceChannel() {
    final prev = currentLearningChannel.value;
    if (prev != null) {
      leaveChannel('learning_voice:$prev');
      currentLearningChannel.value = null;
    }
  }

  void joinSanghaVoiceChannel(String channelId) {
    final prev = currentSanghaChannel.value;
    if (prev != null) {
      leaveChannel('sangha_voice:$prev');
    }
    currentSanghaChannel.value = channelId;
    final isPrivacy = Get.isRegistered<SacredController>() && Get.find<SacredController>().isPrivacyMode.value;
    joinChannel('sangha_voice:$channelId', {'privacy_mode': isPrivacy});
  }

  void leaveSanghaVoiceChannel() {
    final prev = currentSanghaChannel.value;
    if (prev != null) {
      leaveChannel('sangha_voice:$prev');
      currentSanghaChannel.value = null;
    }
  }

  void postFadingBubble(String senderName, String message) {
    final bubble = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': senderName,
      'text': message,
    };
    fadingBubbles.add(bubble);
    Future.delayed(const Duration(seconds: 4), () {
      fadingBubbles.removeWhere((b) => b['id'] == bubble['id']);
    });
  }




  // V2 Channels State
  final RxList<Map<String, dynamic>> participants = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> chatMessages = <Map<String, dynamic>>[].obs;
  final RxMap<String, dynamic> lastSignal = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> lastBroadcast = <String, dynamic>{}.obs;

  final RxBool socketConnected = false.obs;
  final RxBool isReconnecting = false.obs;

  // ── Dharma Chat (private E2EE messaging) ──────────────────────────────

  String? _dharmaChatUserId;

  // Incoming private messages stream
  final RxList<Map<String, dynamic>> incomingPrivateMessages = <Map<String, dynamic>>[].obs;

  // Typing indicators: Map<userId, bool>
  final RxMap<String, bool> typingIndicators = <String, bool>{}.obs;

  // Call signaling
  final RxMap<String, dynamic> callSignals = <String, dynamic>{}.obs;

  // Offline messages received on join
  final RxList<Map<String, dynamic>> offlineMessages = <Map<String, dynamic>>[].obs;

  void joinDharmaChat(String userId) {
    _dharmaChatUserId = userId;
    joinChannel('dharma_chat:$userId');
  }

  void leaveDharmaChat() {
    if (_dharmaChatUserId != null) {
      leaveChannel('dharma_chat:$_dharmaChatUserId');
      _dharmaChatUserId = null;
    }
  }

  /// Send an E2EE private message. The [encryptedPayload] and [nonce] are
  /// already encrypted client-side — the server only relays/stores the blob.
  Future<void> sendPrivateMessage({
    required String targetUserId,
    required String encryptedPayload,
    required String messageType,
    String? messageId,
  }) async {
    await pushRequest('dharma_chat:$_dharmaChatUserId', 'e2ee_message', {
      'target_user_id': targetUserId,
      'encrypted_payload': encryptedPayload,
      'message_type': messageType,
      if (messageId != null) 'message_id': messageId,
    });
  }

  void sendTypingIndicator(String targetUserId) {
    _channelPush('dharma_chat:$_dharmaChatUserId', 'typing', {
      'target_user_id': targetUserId,
    });
  }

  void sendTypingStopped(String targetUserId) {
    _channelPush('dharma_chat:$_dharmaChatUserId', 'typing_stopped', {
      'target_user_id': targetUserId,
    });
  }

  // ── Call Signaling ────────────────────────────────────────────────────

  void initiateCall(String targetUserId, {bool isVideo = false}) {
    final event = isVideo ? 'video_call_initiate' : 'call_initiate';
    _channelPush('dharma_chat:$_dharmaChatUserId', event, {
      'target_user_id': targetUserId,
    });
  }

  void sendCallRinging(String targetUserId) {
    _channelPush('dharma_chat:$_dharmaChatUserId', 'ringing', {
      'target_user_id': targetUserId,
    });
  }

  void acceptCall(String targetUserId) {
    _channelPush('dharma_chat:$_dharmaChatUserId', 'call_accept', {
      'target_user_id': targetUserId,
    });
  }

  void declineCall(String targetUserId) {
    _channelPush('dharma_chat:$_dharmaChatUserId', 'call_decline', {
      'target_user_id': targetUserId,
    });
  }

  void endCall(String targetUserId) {
    _channelPush('dharma_chat:$_dharmaChatUserId', 'call_end', {
      'target_user_id': targetUserId,
    });
  }

  Future<List<Map<String, dynamic>>> getChatHistory(String targetUserId, {int limit = 50, int offset = 0}) async {
    final res = await pushRequest('dharma_chat:$_dharmaChatUserId', 'get_chat_history', {
      'target_user_id': targetUserId,
      'limit': limit,
      'offset': offset,
    });
    return (res['messages'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
  }

  // ── Consultation Chat Methods ─────────────────────────────────────────

  void joinConsultChat(String roomId) {
    if (roomId.isEmpty) return;
    joinChannel('consult_chat:$roomId');
  }

  void leaveConsultChat(String roomId) {
    if (roomId.isEmpty) return;
    leaveChannel('consult_chat:$roomId');
  }

  void sendConsultMessage(String roomId, String body, {String? messageId}) {
    _channelPush('consult_chat:$roomId', 'send_message', {
      'body': body,
      if (messageId != null) 'message_id': messageId,
    });
  }

  void sendConsultTyping(String roomId) {
    _channelPush('consult_chat:$roomId', 'typing', {});
  }

  void sendConsultTypingStopped(String roomId) {
    _channelPush('consult_chat:$roomId', 'typing_stopped', {});
  }

  Future<Map<String, dynamic>> getConsultHistory(String roomId, {int limit = 50, int offset = 0}) async {
    return await pushRequest('consult_chat:$roomId', 'get_history', {
      'limit': limit,
      'offset': offset,
    });
  }

  // ── Institution Topic Chat Methods ─────────────────────────────────────

  void joinInstTopicChat(String roomId) {
    if (roomId.isEmpty) return;
    joinChannel('inst_topic_chat:$roomId');
  }

  void leaveInstTopicChat(String roomId) {
    if (roomId.isEmpty) return;
    leaveChannel('inst_topic_chat:$roomId');
  }

  void sendInstTopicMessage(String roomId, String body, {String? messageId}) {
    _channelPush('inst_topic_chat:$roomId', 'send_message', {
      'body': body,
      if (messageId != null) 'message_id': messageId,
    });
  }

  void sendInstTopicTyping(String roomId) {
    _channelPush('inst_topic_chat:$roomId', 'typing', {});
  }

  void sendInstTopicTypingStopped(String roomId) {
    _channelPush('inst_topic_chat:$roomId', 'typing_stopped', {});
  }

  Future<Map<String, dynamic>> getInstTopicHistory(String roomId, {int limit = 50, int offset = 0}) async {
    return await pushRequest('inst_topic_chat:$roomId', 'get_history', {
      'limit': limit,
      'offset': offset,
    });
  }

  // Queue for pushRequest calls made while socket was disconnected.
  // Replayed on successful reconnect, aborted on permanent close.
  final List<_QueuedRequest> _requestQueue = [];

  // Single deadline timer for the entire queue — fires once if the socket
  // doesn't reconnect within [kQueueTimeout] of the first queued request.
  Timer? _queueDeadline;
  static const _kQueueTimeout = Duration(seconds: 8);

  Future<RealtimeCommunicationService> init() async {
    try {
      final storage = GetStorage();
      final cached = storage.read<Map>('cached_presence_data');
      if (cached != null) {
        presenceData.addAll(Map<String, dynamic>.from(cached));
      }
    } catch (_) {}

    ever(currentRoute, (route) {
      if (socketConnected.value) {
        _channelPush('learning_hub:index', 'route_changed', {'route': route});
      }
    });

    ever(currentNavIndex, (index) {
      if (socketConnected.value) {
        _channelPush('learning_hub:index', 'nav_index_changed', {'nav_index': index});
        _channelPush('sangha_view:index', 'nav_index_changed', {'nav_index': index});
      }
    });

    await connect();
    return this;
  }

  int _connectGeneration = 0;

  Future<void> connect() async {
    final gen = ++_connectGeneration;
    await _disconnect();
    if (gen != _connectGeneration) return;
    final rawUrl = SecureConfig.get('PHOENIX_SOCKET_URL', fallback: 'wss://api.dharmakendra.com/socket');
    final auth = Get.find<AuthController>();
    final userId = auth.currentUserId;
    final name = auth.currentUser.value?.name ?? '';
    final role = DharmaRoles.toGameRole(auth.currentUser.value?.role);

    // Construct the socket URL with vsn=2.0.0 (Phoenix JSON protocol version 2)
    final socketBase = rawUrl.endsWith('/websocket') ? rawUrl : '$rawUrl/websocket';
    final wsUrl =
        '$socketBase?vsn=2.0.0&user_id=${Uri.encodeComponent(userId)}&name=${Uri.encodeComponent(name)}&mode=2d&client_type=flutter_2d&role=${Uri.encodeComponent(role)}';

    try {
      debugPrint('[WS] Connecting directly via HTTP/1.1 Upgrade to $wsUrl ...');
      final ws = await WebSocket.connect(wsUrl).timeout(const Duration(seconds: 10));
      if (gen != _connectGeneration) {
        try {
          await ws.close();
        } catch (_) {}
        return;
      }
      _webSocket = ws;
      debugPrint('[WS] Connections established, joining channels...');

      _socketSubscription = _webSocket!.listen(
        (data) => _onMessageReceived(data),
        onDone: () => _onConnectionClosed(),
        onError: (err) => _onConnectionError(err),
      );

      // Start Phoenix heartbeat keepalive (every 30 seconds)
      _startHeartbeat();

      // Register all default topics idempotently without skipping them if an
      // earlier service (e.g. WatchParty/Sacred) already queued a topic before connect.
      final topicsToJoin = syncDefaultTopicsOnConnect(userId);
      for (final topic in topicsToJoin) {
        _sendJoin(topic);
      }

      isReconnecting.value = false;
      socketConnected.value = true;

      // Drain any requests queued while the socket was down
      _drainRequestQueue();
    } catch (e) {
      if (gen != _connectGeneration) return;
      debugPrint('[WS] Connection Failed: $e');
      socketConnected.value = false;
      isReconnecting.value = true;
      _scheduleReconnect();
    }
  }

  /// Drains all queued pushRequest calls by sending them over the now-open socket.
  void _drainRequestQueue() {
    _queueDeadline?.cancel();
    _queueDeadline = null;
    final queue = List<_QueuedRequest>.from(_requestQueue);
    _requestQueue.clear();
    for (final req in queue) {
      _ref++;
      final currentRef = _ref.toString();
      _pendingRequests[currentRef] = req.completer;
      _channelPush(req.topic, req.event, req.payload, refOverride: currentRef);
    }
  }

  /// Fires when the queue deadline timer expires — fails all queued requests
  /// at once instead of making each caller wait individually.
  void _failQueuedRequests() {
    _queueDeadline = null;
    final queue = List<_QueuedRequest>.from(_requestQueue);
    _requestQueue.clear();
    for (final req in queue) {
      if (!req.completer.isCompleted) {
        req.completer.completeError(
          const SocketException('WebSocket server unreachable after 8s'),
        );
      }
    }
  }

  Future<void> _disconnect() async {
    socketConnected.value = false;
    _topicJoinRefs.clear();
    _queueDeadline?.cancel();
    _queueDeadline = null;
    _heartbeatTimer?.cancel();
    _socketSubscription?.cancel();
    // Fail pending requests — they are bound to the old socket refs.
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.completeError(const SocketException('WebSocket connection lost'));
      }
    }
    _pendingRequests.clear();
    // NOTE: _requestQueue intentionally NOT cleared here — it survives
    // reconnection attempts and gets drained on success or aborted on close.
    try {
      await _webSocket?.close();
    } catch (_) {}
    _webSocket = null;
  }

  /// Fails ALL pending + queued requests. Called only on permanent close.
  void _abortAllRequests() {
    _queueDeadline?.cancel();
    _queueDeadline = null;
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.completeError(const SocketException('WebSocket connection lost'));
      }
    }
    _pendingRequests.clear();
    for (final req in _requestQueue) {
      if (!req.completer.isCompleted) {
        req.completer.completeError(const SocketException('WebSocket connection permanently lost'));
      }
    }
    _requestQueue.clear();
  }

  void _onConnectionClosed() {
    debugPrint('[WS] Connection closed by server.');
    socketConnected.value = false;
    isReconnecting.value = true;
    _scheduleReconnect();
  }

  void _onConnectionError(dynamic err) {
    debugPrint('[WS] Connection error: $err');
    socketConnected.value = false;
    isReconnecting.value = true;
    _scheduleReconnect();
  }

  Timer? _reconnectTimer;
  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      debugPrint('[WS] Retrying direct connection...');
      connect();
    });
  }

  Future<void> reconnect() async {
    await connect();
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_webSocket != null && _webSocket!.readyState == WebSocket.open) {
        _send(null, 'phoenix', 'heartbeat', {});
      }
    });
  }

  @visibleForTesting
  Set<String> get joinedTopicsForTest => Set.unmodifiable(_joinedTopics);

  @visibleForTesting
  Map<String, Map<String, dynamic>> get topicJoinPayloadsForTest =>
      _topicJoinPayloads.map((k, v) => MapEntry(k, Map<String, dynamic>.from(v)));

  /// Ensures all mandatory default channels are registered in [_joinedTopics]
  /// without discarding channels (such as watch_party:* or user-switched world:*)
  /// that callers requested before [connect] completed.
  @visibleForTesting
  List<String> syncDefaultTopicsOnConnect(String userId) {
    final defaults = <String>[
      'discover:map',
      'discover:buddies',
      'position:lobby',
      'world:clock',
      'world:${activeWorldCity.value}',
      'chat:lobby',
      'learning:lobby',
      'dharma_buddies:index',
    ];
    for (final topic in defaults) {
      _joinedTopics.add(topic);
    }
    _joinedTopics.add('learning_hub:index');
    _topicJoinPayloads['learning_hub:index'] = {
      'nav_index': currentNavIndex.value,
      'route': currentRoute.value,
    };
    _joinedTopics.add('sangha_view:index');
    _topicJoinPayloads['sangha_view:index'] = {
      'nav_index': currentNavIndex.value,
    };
    if (_dharmaChatUserId != null && _dharmaChatUserId != userId) {
      _joinedTopics.remove('dharma_chat:$_dharmaChatUserId');
      _joinedTopics.remove('user:$_dharmaChatUserId');
      _dharmaChatUserId = null;
    }
    if (userId != 'anonymous_user' && userId != 'anonymous' && userId.isNotEmpty) {
      _dharmaChatUserId = userId;
      _joinedTopics.add('dharma_chat:$userId');
      _joinedTopics.add('user:$userId');
    }
    return _joinedTopics.toList(growable: false);
  }

  void joinChannel(String topic, [Map<String, dynamic>? payload]) {
    final alreadyJoined = _joinedTopics.contains(topic) && _topicJoinRefs.containsKey(topic);
    _joinedTopics.add(topic);
    if (payload != null) {
      _topicJoinPayloads[topic] = payload;
    } else {
      _topicJoinPayloads.remove(topic);
    }
    if (!alreadyJoined && _webSocket != null && _webSocket!.readyState == WebSocket.open) {
      _sendJoin(topic, payload);
    }
  }

  void leaveChannel(String topic) {
    final joinRef = _topicJoinRefs.remove(topic);
    _joinedTopics.remove(topic);
    _topicJoinPayloads.remove(topic);
    if (joinRef != null && _webSocket != null && _webSocket!.readyState == WebSocket.open) {
      _send(joinRef, topic, 'phx_leave', {});
    }
  }

  void _sendJoin(String topic, [Map<String, dynamic>? payload]) {
    _ref++;
    final joinMessageRef = _ref.toString();
    _topicJoinRefs[topic] = joinMessageRef;
    final load = payload ?? _topicJoinPayloads[topic] ?? {};
    _send(null, topic, 'phx_join', load, refOverride: joinMessageRef);
  }

  void _channelPush(String topic, String event, Map<String, dynamic> payload, {String? refOverride}) {
    final joinRef = _topicJoinRefs[topic];
    if (joinRef == null) {
      debugPrint('[WS] Cannot push to $topic — no join ref (channel not joined)');
      if (refOverride != null && _pendingRequests.containsKey(refOverride)) {
        _pendingRequests.remove(refOverride)!.completeError(
          SocketException('Channel not joined: $topic'),
        );
      }
      return;
    }
    _send(joinRef, topic, event, payload, refOverride: refOverride);
  }

  // Generic Request-Reply async pusher helper.
  // If the socket is disconnected, the request is queued and replayed on reconnect.
  // If the socket never reconnects, the completer eventually times out.
  Future<Map<String, dynamic>> pushRequest(String topic, String event, Map<String, dynamic> payload) {
    final completer = Completer<Map<String, dynamic>>();

    if (!socketConnected.value) {
      // Queue the request — will be replayed once the socket reconnects
      final isFirstQueued = _requestQueue.isEmpty;
      _requestQueue.add(_QueuedRequest(
        topic: topic,
        event: event,
        payload: payload,
        completer: completer,
      ));
      // Start a single deadline timer for the entire queue
      if (isFirstQueued) {
        _queueDeadline = Timer(_kQueueTimeout, _failQueuedRequests);
      }
      // Return the future — it will complete when the socket reconnects and the
      // request is replayed, or when the queue deadline fires.
      return completer.future;
    }

    // Re-join if topic is tracked but join ref was lost (hot reload / channel crash)
    if (_topicJoinRefs[topic] == null &&
        _webSocket != null &&
        _webSocket!.readyState == WebSocket.open) {
      _joinedTopics.add(topic);
      _sendJoin(topic);
    }

    _ref++;
    final currentRef = _ref.toString();
    _pendingRequests[currentRef] = completer;

    _channelPush(topic, event, payload, refOverride: currentRef);

    return completer.future.timeout(
      const Duration(seconds: 8),
      onTimeout: () {
        _pendingRequests.remove(currentRef);
        throw TimeoutException('WebSocket request timed out on event: $event');
      },
    );
  }



  void _send(String? joinRef, String topic, String event, Map<String, dynamic> payload, {String? refOverride}) {
    if (_webSocket == null || _webSocket!.readyState != WebSocket.open) {
      debugPrint('[WS] Warning: Cannot send message, socket is not open');
      // Fail the pending completer immediately so the caller doesn't wait 8s for a timeout
      if (refOverride != null && _pendingRequests.containsKey(refOverride)) {
        _pendingRequests.remove(refOverride)!.completeError(
          const SocketException('WebSocket not open, cannot send message'),
        );
      }
      return;
    }
    
    final currentRef = refOverride ?? (++_ref).toString();
    final messageArray = [
      joinRef,
      currentRef,
      topic,
      event,
      payload
    ];

    try {
      final encoded = jsonEncode(messageArray);
      _webSocket!.add(encoded);
    } catch (e) {
      debugPrint('[WS] Send Error: $e');
    }
  }

  void _onMessageReceived(dynamic data) {
    if (data is! String) return;

    try {
      final decoded = jsonDecode(data);
      if (decoded is List && decoded.length >= 5) {
        final ref = decoded[1] as String?;
        final topic = decoded[2] as String;
        final event = decoded[3] as String;
        final payload = decoded[4] as Map<String, dynamic>;

        // Resolve Completer if it was a pushRequest reply
        if (ref != null && _pendingRequests.containsKey(ref)) {
          final isErrorReply = payload['status'] == 'error';
          final completer = _pendingRequests.remove(ref)!;
          if (isErrorReply && _joinedTopics.contains(topic)) {
            _topicJoinRefs.remove(topic);
            _sendJoin(topic);
          }
          if (payload['status'] == 'ok') {
            completer.complete(payload['response'] as Map<String, dynamic>? ?? {});
          } else {
            completer.completeError(Exception(payload['response']?.toString() ?? 'Phoenix reply error'));
          }
          return;
        }

        if (event == 'phx_close' || event == 'phx_error') {
          debugPrint('[WS] Channel $topic closed/errored by server.');
          _topicJoinRefs.remove(topic);
          return;
        }

        _handleChannelMessage(topic, event, payload);
      }
    } catch (e) {
      debugPrint('[WS] Parse Error: $e');
    }
  }
  void _handleChannelMessage(String topic, String event, Map<String, dynamic> payload) {
    if (topic.startsWith('learning_voice:')) {
      if (event == 'presence_state') {
        _updateLearningPresence(payload);
      } else if (event == 'presence_diff') {
        _updateLearningPresenceDiff(payload);
      } else if (event == 'new_speech_message') {
        final sender = payload['sender_name'] ?? 'Pilgrim';
        final text = payload['text'] ?? '';
        postFadingBubble(sender, text);
      } else if (event == 'speaker_update') {
        final speakers = (payload['speakers'] as List?)?.cast<String>() ?? [];
        activeSpeakers.assignAll(speakers);
      }
    }

    if (topic.startsWith('sangha_voice:')) {
      if (event == 'presence_state') {
        _updateSanghaPresence(payload);
      } else if (event == 'presence_diff') {
        _updateSanghaPresenceDiff(payload);
      }
    }

    if (topic == 'sangha_view:index') {
      if (event == 'voice_presence_state') {
        _handleVoicePresenceState(payload);
      } else if (event == 'voice_presence_diff') {
        _handleVoicePresenceDiff(payload);
      }
    }

    // discover:buddies presence updates
    if (topic == 'discover:buddies') {
      if (event == 'presence_state') {
        _updatePresence(payload);
      } else if (event == 'presence_diff') {
        _updatePresenceDiff(payload);
      }
    }

    // discover:map status updates
    if (topic == 'discover:map') {
      if (event == 'sacred_time_update') {
        final institutionId = payload['institution_id'] as int?;
        final status = payload['status'] as String?;
        if (institutionId != null && status != null) {
          sacredTimeStatus[institutionId] = status;
        }
      }
    }

    // position:lobby coordinates updates
    if (topic == 'position:lobby') {
      if (event == 'sync_locations') {
        final list = payload['locations'] as List<dynamic>?;
        if (list != null) {
          participants.assignAll(list.map((e) => Map<String, dynamic>.from(e)).toList());
        }
      } else if (event == 'location_updated') {
        final userId = payload['user_id']?.toString();
        if (userId != null && userId.isNotEmpty) {
          final idx = participants.indexWhere((p) => p['user_id']?.toString() == userId);
          if (idx != -1) {
            participants[idx] = payload;
          } else {
            participants.add(payload);
          }
        }
      } else if (event == 'location_removed') {
        final userId = payload['user_id']?.toString();
        if (userId != null && userId.isNotEmpty) {
          participants.removeWhere((p) => p['user_id']?.toString() == userId);
        }
      }
    }

    // Global accelerated sacred clock & city ritual channels
    if (topic == 'world:clock' || topic.startsWith('world:')) {
      _handleWorldMessage(topic, event, payload);
    }

    // Shared WatchParty WebRTC audio signaling
    if (topic.startsWith('watch_party:')) {
      lastWatchPartySignal.value = {
        'topic': topic,
        'event': event,
        'payload': payload,
      };
    }

    // chat:lobby chat & signaling updates
    if (topic == 'chat:lobby') {
      if (event == 'message_received') {
        chatMessages.add(payload);
      } else if (event == 'webrtc_signal_received') {
        lastSignal.value = payload;
      } else if (event == 'mediasoup_broadcast_received') {
        lastBroadcast.value = payload;
      }
    }

    // dharma_chat:private E2EE messaging, typing, calls
    if (topic.startsWith('dharma_chat:')) {
      switch (event) {
        case 'connection_request_accepted':
          try {
            Get.find<SanghaController>().fetchFollowedEntities(force: true);
          } catch (_) {}
          break;
        case 'e2ee_message':
          _persistIncomingMessage(payload);
          incomingPrivateMessages.add(payload);
          break;
        case 'typing':
          final senderId = payload['sender_id'] as String?;
          if (senderId != null) typingIndicators[senderId] = true;
          break;
        case 'typing_stopped':
          final senderId = payload['sender_id'] as String?;
          if (senderId != null) typingIndicators[senderId] = false;
          break;
        case 'offline_messages':
          final msgs = payload['messages'] as List? ?? [];
          for (final msg in msgs) {
            _persistIncomingMessage(Map<String, dynamic>.from(msg));
          }
          offlineMessages.addAll(msgs.map((e) => Map<String, dynamic>.from(e)));
          break;
        case 'call_initiate':
        case 'video_call_initiate':
        case 'ringing':
        case 'call_accept':
        case 'call_decline':
        case 'call_end':
          callSignals.value = {...payload, 'event': event};
          break;
      }
    }

    if (topic.startsWith('consult_chat:')) {
      lastConsultEvent.value = {'event': event, 'payload': payload, 'topic': topic};
    }

    if (topic.startsWith('inst_topic_chat:')) {
      lastInstTopicEvent.value = {'event': event, 'payload': payload, 'topic': topic};
    }

    if (topic == 'learning:lobby') {
      if (event == 'new_institution_post' || event == 'delete_institution_post' || event == 'membership_updated') {
        lastInstitutionEvent.value = {'event': event, 'payload': payload};
      }
    }

    if (topic.startsWith('org_')) {
      if (event == 'new_message') {
        try {
          Get.find<SanghaController>().handleChannelMessage(topic, payload);
        } catch (_) {}
      }
    }

    if (topic.startsWith('user:')) {
      lastUserNotificationEvent.value = {'event': event, 'payload': payload, 'topic': topic};
    }

    if (topic.startsWith('introduction:')) {
      lastIntroductionEvent.value = {'event': event, 'payload': payload, 'topic': topic};
    }

    if (topic.startsWith('charcha:')) {
      lastCharchaEvent.value = {'event': event, 'payload': payload, 'topic': topic};
    }
  }

  void pushCharcha(String topic, String event, Map<String, dynamic> payload) {
    _channelPush(topic, event, payload);
  }

  @visibleForTesting
  void handleMessageForTest(String topic, String event, Map<String, dynamic> payload) {
    _handleChannelMessage(topic, event, payload);
  }

  @visibleForTesting
  void handleWorldMessageForTest(String topic, String event, Map<String, dynamic> payload) {
    _handleWorldMessage(topic, event, payload);
  }

  void _handleWorldMessage(String topic, String event, Map<String, dynamic> payload) {
    final stSvc = Get.isRegistered<SacredTimeService>() ? SacredTimeService.to : null;
    if (event == 'clock_sync' || event == 'clock_tick') {
      worldClock.assignAll(payload);
      stSvc?.applyServerClockPayload(payload);
    } else if (event == 'ritual_state_sync' || event == 'prahara_changed' || event == 'ritual_state_changed') {
      if (payload['clock'] is Map) {
        final clk = Map<String, dynamic>.from(payload['clock'] as Map);
        worldClock.assignAll(clk);
        stSvc?.applyServerClockPayload(clk);
      }
      if (payload['city_state'] is Map) {
        final cs = Map<String, dynamic>.from(payload['city_state'] as Map);
        cityRitualState.assignAll(cs);
        stSvc?.applyRitualState(cs);
      }
      if (payload['last_checkin'] is Map) {
        final lc = Map<String, dynamic>.from(payload['last_checkin'] as Map);
        lastDutyCheckin.value = lc;
        final localUid = Get.isRegistered<AuthController>()
            ? Get.find<AuthController>().currentUserId
            : (_dharmaChatUserId ?? '');
        final checkinUid = lc['user_id']?.toString() ?? '';
        if (stSvc != null &&
            localUid.isNotEmpty &&
            checkinUid == localUid &&
            (lc['duty_id']?.toString() ?? '').isNotEmpty) {
          stSvc.recordRemoteDutyCheckin(
            city: payload['city']?.toString() ?? activeWorldCity.value,
            role: lc['role']?.toString() ?? stSvc.activeRoleId.value,
            dutyId: lc['duty_id'].toString(),
            karmaAwarded: (lc['karma_awarded'] as num?)?.toInt() ?? 0,
            coinsAwarded: (lc['coins_awarded'] as num?)?.toInt() ?? 0,
            alreadyCompleted: lc['already_completed'] == true,
          );
        }
      }
    } else if (event == 'world_event_triggered') {
      latestWorldEvent.value = Map<String, dynamic>.from(payload);
      worldEvents.insert(0, Map<String, dynamic>.from(payload));
      if (worldEvents.length > 20) worldEvents.removeLast();
    } else if (event == 'pilgrim_interact') {
      lastPilgrimInteract.value = Map<String, dynamic>.from(payload);
    }
  }

  void switchWorldCity(String city) {
    final raw = city.trim().toLowerCase();
    if (raw.isEmpty) return;
    final norm = SacredTimeService.anchorForCity(raw).id;
    final prev = activeWorldCity.value;
    if (prev != norm) {
      leaveChannel('world:$prev');
      activeWorldCity.value = norm;
    }
    if (Get.isRegistered<SacredTimeService>()) {
      final st = SacredTimeService.to;
      st.activeCity.value = norm;
      st.refreshActiveDuty(st.activeRoleId.value, city: norm);
    }
    joinChannel('world:$norm');
  }

  void joinWatchPartyChannel(String roomCode, Map<String, dynamic> params) {
    joinChannel('watch_party:${roomCode.trim().toUpperCase()}', params);
  }

  void leaveWatchPartyChannel(String roomCode) {
    leaveChannel('watch_party:${roomCode.trim().toUpperCase()}');
  }

  void pushWatchParty(String roomCode, String event, Map<String, dynamic> payload) {
    _channelPush('watch_party:${roomCode.trim().toUpperCase()}', event, payload);
  }

  void pushWorldEvent({
    required String type,
    required String city,
    String landmarkId = 'bihari',
    double x = 0.0,
    double y = 1.2,
    double z = 0.0,
    double? lat,
    double? lon,
    String role = 'DEVOTEE',
    Map<String, dynamic>? extra,
  }) {
    final normCity = city.trim().toLowerCase();
    final ll = (lat != null && lon != null)
        ? (lat: lat, lon: lon)
        : SacredTimeService.local3dToLatLon(normCity, x, z);
    _channelPush('world:$normCity', 'networked_world_event', {
      'type': type,
      'city': normCity,
      'landmark_id': landmarkId,
      'pos': [x, y, z],
      'lat': ll.lat,
      'lon': ll.lon,
      'role': role,
      if (extra != null) ...extra,
    });
  }

  void pushPilgrimInteract({
    required String city,
    required String targetId,
    required String kind,
    required String message,
    String voiceRoom = '',
  }) {
    final normCity = city.trim().toLowerCase();
    _channelPush('world:$normCity', 'pilgrim_interact', {
      'city': normCity,
      'target_id': targetId,
      'kind': kind,
      'message': message,
      if (voiceRoom.isNotEmpty) 'voice_room': voiceRoom,
    });
  }

  Future<Map<String, dynamic>> pushDutyCheckin({
    required String city,
    required String role,
    required String dutyId,
    String name = 'Pilgrim',
    String landmarkId = '',
    double? x,
    double? z,
  }) async {
    final rawCity = city.trim().toLowerCase();
    final normCity = SacredTimeService.anchorForCity(rawCity).id;
    final normRole = role.trim().toUpperCase().isEmpty ? 'DEVOTEE' : role.trim().toUpperCase();
    final resp = await pushRequest('world:$normCity', 'duty_checkin', {
      'city': normCity,
      'role': normRole,
      'duty_id': dutyId,
      'name': name,
      if (landmarkId.isNotEmpty) 'landmark_id': landmarkId,
      if (x != null) 'x': x,
      if (z != null) 'z': z,
    });
    if (resp['city_state'] is Map) {
      final cs = Map<String, dynamic>.from(resp['city_state'] as Map);
      cityRitualState.assignAll(cs);
      if (Get.isRegistered<SacredTimeService>()) {
        SacredTimeService.to.applyRitualState(cs);
      }
    }
    if (resp['accepted'] == true) {
      lastDutyCheckin.value = resp;
    }
    return resp;
  }

  // --- V2 Action APIs ---

  void updateLocation(
    double lat,
    double lon, {
    double alt = 0.0,
    String mode = '2d',
    double? x,
    double? y,
    double? z,
    double yaw = 0.0,
    String role = 'DEVOTEE',
    String city = 'Vrindavan',
    bool isVirtual = false,
    String animState = 'idle',
    bool isMicOn = false,
    bool isSpeaking = false,
    double voiceLevel = 0.0,
    String? voiceRoom,
  }) {
    final normCity = city.trim().toLowerCase();
    final l3d = (x != null && z != null)
        ? (x: x, z: z)
        : SacredTimeService.latLonToLocal3d(normCity, lat, lon);
    final payload = <String, dynamic>{
      'lat': lat,
      'lon': lon,
      'alt': alt,
      'mode': mode,
      'client_type': 'flutter_2d',
      'x': l3d.x,
      'y': y ?? alt,
      'z': l3d.z,
      'yaw': yaw,
      'role': role,
      'city': SacredTimeService.anchorForCity(normCity).displayName,
      'is_virtual': isVirtual,
      'anim_state': animState,
      'is_mic_on': isMicOn,
      'is_speaking': isSpeaking,
      'voice_level': voiceLevel,
      if (voiceRoom != null && voiceRoom.isNotEmpty) 'voice_room': voiceRoom,
    };
    outgoingLocationLog.add(Map<String, dynamic>.from(payload));
    if (outgoingLocationLog.length > 50) {
      outgoingLocationLog.removeAt(0);
    }
    _channelPush('position:lobby', 'update_location', payload);
  }

  void sendChatMessage(String body) {
    _channelPush('chat:lobby', 'new_message', {'body': body});
  }

  void sendWebRTCSignal(String targetUserId, Map<String, dynamic> signal) {
    _channelPush('chat:lobby', 'webrtc_signal', {
      'to': targetUserId,
      'signal': signal
    });
  }

  void sendMediasoupBroadcast(Map<String, dynamic> data) {
    _channelPush('chat:lobby', 'mediasoup_broadcast', data);
  }

  Future<void> sendSOS(double lat, double lon, String userId) async {
    _channelPush('discover:map', 'sos_alert', {
      'user_id': userId,
      'lat': lat,
      'lon': lon,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // --- Presence Extraction Helpers ---

  void _updatePresence(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final Map<String, dynamic> flat = {};
    payload.forEach((key, value) {
      final metas = value['metas'] as List<dynamic>?;
      if (metas != null && metas.isNotEmpty) {
        flat[key] = Map<String, dynamic>.from(metas.first);
      }
    });
    presenceData.addAll(flat);
    _savePresenceToStorage();
  }

  void _updatePresenceDiff(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final joins = payload['joins'] as Map<String, dynamic>?;
    final leaves = payload['leaves'] as Map<String, dynamic>?;

    if (joins != null) {
      final Map<String, dynamic> flatJoins = {};
      joins.forEach((key, value) {
        final metas = value['metas'] as List<dynamic>?;
        if (metas != null && metas.isNotEmpty) {
          flatJoins[key] = Map<String, dynamic>.from(metas.first);
        }
      });
      presenceData.addAll(flatJoins);
    }
    if (leaves != null) {
      final storage = GetStorage();
      final Map<String, dynamic> lastSeenMap = Map<String, dynamic>.from(storage.read<Map>('cached_last_seen') ?? {});
      final nowStr = DateTime.now().toIso8601String();
      for (var key in leaves.keys) {
        presenceData.remove(key);
        lastSeenMap[key.toString()] = nowStr;
      }
      try {
        storage.write('cached_last_seen', lastSeenMap);
      } catch (_) {}
    }
    _savePresenceToStorage();
  }

  void _savePresenceToStorage() {
    try {
      final storage = GetStorage();
      final Map<String, dynamic> cachedPresence = {};
      presenceData.forEach((key, value) {
        cachedPresence[key] = value;
      });
      storage.write('cached_presence_data', cachedPresence);

      final Map<String, dynamic> lastSeenMap = Map<String, dynamic>.from(storage.read<Map>('cached_last_seen') ?? {});
      presenceData.forEach((key, value) {
        final onlineAt = value['online_at'] ?? DateTime.now().toIso8601String();
        lastSeenMap[key] = onlineAt;
      });
      storage.write('cached_last_seen', lastSeenMap);
    } catch (e) {
      debugPrint('[WS] _savePresenceToStorage error: $e');
    }
  }



  void _persistIncomingMessage(Map<String, dynamic> payload) {
    try {
      final storage = GetStorage();
      final auth = Get.find<AuthController>();
      final currentUserId = auth.currentUserId;
      if (currentUserId.isEmpty) return;

      final senderId = payload['sender_id']?.toString() ?? payload['sender_user_id']?.toString();
      if (senderId == null || senderId == currentUserId) return;

      final key = 'chat_messages_${currentUserId}_$senderId';
      final List<dynamic> stored = storage.read<List>(key) ?? [];
      
      final content = payload['content'] as Map<String, dynamic>? ?? {};
      final encryptedPayload = content['encrypted_payload'] as String? ?? payload['encrypted_payload'] as String? ?? '';
      final displayText = encryptedPayload.isNotEmpty ? encryptedPayload : '...';
      final msgType = payload['message_type'] as String? ?? content['message_type'] as String? ?? 'text';
      final mediaUrl = payload['media_url'] as String? ?? content['media_url'] as String?;
      final timestamp = payload['created_at'] as String? ?? payload['timestamp'] as String? ?? DateTime.now().toIso8601String();
      final timeStr = TimeUtils.formatMessageBubbleTime(timestamp);
      final msgId = payload['message_id'] as String? ?? payload['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString();

      final newMsg = {
        'content': displayText,
        'is_me': false,
        'type': msgType,
        'mediaUrl': mediaUrl,
        'time': timeStr,
        'messageId': msgId,
        'timestamp': timestamp,
      };

      stored.add(newMsg);
      if (stored.length > 100) {
        stored.removeRange(0, stored.length - 100);
      }
      storage.write(key, stored);

      final listKey = 'chat_interacted_list_$currentUserId';
      final List<dynamic> rawList = storage.read<List>(listKey) ?? [];
      final List<Map<String, dynamic>> interactedList = rawList.map((e) => Map<String, dynamic>.from(e)).toList();

      final existingIndex = interactedList.indexWhere((element) => element['entity_id']?.toString() == senderId);
      final senderName = payload['sender_name']?.toString() ?? payload['name']?.toString() ?? 'Dharma Buddy';
      final buddyData = {
        'entity_id': senderId,
        'entity_type': 'buddy',
        'name': senderName,
        'latest_message': msgType == 'text' ? displayText : '[Media]',
        'time_ago': timeStr,
        'timestamp': timestamp,
      };

      if (existingIndex != -1) {
        interactedList.removeAt(existingIndex);
      }
      interactedList.insert(0, buddyData);
      storage.write(listKey, interactedList);
      
      try {
        Get.find<SanghaController>().fetchFollowedEntities(force: true);
      } catch (_) {}
    } catch (e) {
      debugPrint('[WS] _persistIncomingMessage error: $e');
    }
  }

  void _updateLearningPresence(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final Map<String, dynamic> flat = {};
    payload.forEach((key, value) {
      final metas = value['metas'] as List<dynamic>?;
      if (metas != null && metas.isNotEmpty) {
        flat[key] = Map<String, dynamic>.from(metas.first);
      }
    });
    learningPresenceData.addAll(flat);
  }

  void _updateLearningPresenceDiff(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final joins = payload['joins'] as Map<String, dynamic>?;
    final leaves = payload['leaves'] as Map<String, dynamic>?;

    if (joins != null) {
      final Map<String, dynamic> flatJoins = {};
      joins.forEach((key, value) {
        final metas = value['metas'] as List<dynamic>?;
        if (metas != null && metas.isNotEmpty) {
          flatJoins[key] = Map<String, dynamic>.from(metas.first);
        }
      });
      learningPresenceData.addAll(flatJoins);
    }
    if (leaves != null) {
      for (var key in leaves.keys) {
        learningPresenceData.remove(key);
      }
    }
  }

  void _updateSanghaPresence(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final Map<String, dynamic> flat = {};
    payload.forEach((key, value) {
      final metas = value['metas'] as List<dynamic>?;
      if (metas != null && metas.isNotEmpty) {
        flat[key] = Map<String, dynamic>.from(metas.first);
      }
    });
    sanghaPresenceData.addAll(flat);
  }

  void _updateSanghaPresenceDiff(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final joins = payload['joins'] as Map<String, dynamic>?;
    final leaves = payload['leaves'] as Map<String, dynamic>?;

    if (joins != null) {
      final Map<String, dynamic> flatJoins = {};
      joins.forEach((key, value) {
        final metas = value['metas'] as List<dynamic>?;
        if (metas != null && metas.isNotEmpty) {
          flatJoins[key] = Map<String, dynamic>.from(metas.first);
        }
      });
      sanghaPresenceData.addAll(flatJoins);
    }
    if (leaves != null) {
      for (var key in leaves.keys) {
        sanghaPresenceData.remove(key);
      }
    }
  }

  void _handleVoicePresenceState(Map<String, dynamic>? payload) {
    if (payload == null) return;
    payload.forEach((channelId, val) {
      final Map<String, dynamic> flat = {};
      if (val is Map) {
        val.forEach((key, presenceVal) {
          if (presenceVal is Map) {
            final metas = presenceVal['metas'] as List<dynamic>?;
            if (metas != null && metas.isNotEmpty) {
              flat[key.toString()] = Map<String, dynamic>.from(metas.first);
            }
          }
        });
      }
      voiceChannelPresences[channelId] = flat;
    });
  }

  void _handleVoicePresenceDiff(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final channelId = payload['channel_id']?.toString();
    final diff = payload['diff'] as Map<String, dynamic>?;
    if (channelId == null || diff == null) return;

    final current = Map<String, dynamic>.from(voiceChannelPresences[channelId] ?? {});

    final joins = diff['joins'] as Map<String, dynamic>?;
    final leaves = diff['leaves'] as Map<String, dynamic>?;

    if (joins != null) {
      joins.forEach((key, value) {
        if (value is Map) {
          final metas = value['metas'] as List<dynamic>?;
          if (metas != null && metas.isNotEmpty) {
            current[key.toString()] = Map<String, dynamic>.from(metas.first);
          }
        }
      });
    }

    if (leaves != null) {
      for (var key in leaves.keys) {
        current.remove(key.toString());
      }
    }

    voiceChannelPresences[channelId] = current;
  }

  void updatePrivacy(bool privacy) {
    privacyMode.value = privacy;
    if (socketConnected.value) {
      _channelPush('dharma_buddies:index', 'update_privacy', {'privacy': privacy});
      _channelPush('learning_hub:index', 'update_privacy', {'privacy': privacy});
      _channelPush('sangha_view:index', 'update_privacy', {'privacy': privacy});
    }
  }

  void updateGps(bool enabled) {
    gpsEnabled.value = enabled;
    if (socketConnected.value) {
      _channelPush('dharma_buddies:index', 'update_gps', {'gps_enabled': enabled});
    }
  }

  @override
  void onClose() {
    _abortAllRequests();
    _disconnect();
    _reconnectTimer?.cancel();
    super.onClose();
  }
}
