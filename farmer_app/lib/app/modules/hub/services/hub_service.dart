import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:phoenix_socket/phoenix_socket.dart';
import 'package:uuid/uuid.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import 'package:dharma_kendra/app/data/services/secure_config.dart';
import 'package:dharma_kendra/app/data/services/realtime_communication_service.dart';
import 'package:dharma_kendra/app/data/services/sacred_time_service.dart';
import '../models/hub_participant.dart';
import '../models/hub_entity.dart';
import '../models/hub_chat_message.dart';

class HubService extends GetxService {
  static HubService get to => Get.find();

  PhoenixSocket? _socket;
  PhoenixChannel? _retChannel;
  PhoenixChannel? _hubChannel;
  PhoenixPresence? _presence;
  WebSocket? _protooWs;

  final connected = false.obs;
  final joined = false.obs;
  final error = Rx<String?>(null);
  final connectionState = 'disconnected'.obs; // disconnected | socket_connected | ret_joined | hub_joined | dialog_connected

  final participants = <String, HubParticipant>{}.obs;
  final entities = <String, HubEntity>{}.obs;
  final chatMessages = <HubChatMessage>[].obs;

  final localPosition = Vector3(0, 0, 0).obs;
  final localRotation = 0.0.obs;

  final participantList = <HubParticipant>[].obs;

  String _sessionId = '';
  String _sessionToken = '';
  String _permsToken = '';
  String _hubId = '';
  Map<String, dynamic>? _hubMeta;
  int _protooReqId = 0;
  final Map<int, Completer<Map<String, dynamic>>> _pendingRequests = {};

  // Mediasoup state
  Map<String, dynamic>? _routerRtpCapabilities;
  final Map<String, dynamic> _producers = {}; // tag -> { id, kind }
  final Map<String, dynamic> _consumers = {}; // consumerId -> { id, producerId, kind, peerId }
  bool _protooConnected = false;

  // Callbacks for media events
  Function(String peerId, String consumerId, String kind, dynamic track)? onRemoteTrack;
  Function(String peerId, String consumerId)? onRemoteTrackRemoved;
  Function()? onDialogConnected;

  String get sessionId => _sessionId;
  String get currentHubId => _hubId;
  String get sessionToken => _sessionToken;
  String get permsToken => _permsToken;
  Map<String, dynamic>? get hubMeta => _hubMeta;
  Map<String, dynamic>? get routerRtpCapabilities => _routerRtpCapabilities;
  bool get protooConnected => _protooConnected;
  Map<String, dynamic> get producers => _producers;
  Map<String, dynamic> get consumers => _consumers;

  StreamSubscription? _nafSub;
  StreamSubscription? _nafrSub;
  StreamSubscription? _messageSub;
  StreamSubscription? _hubRefreshSub;
  Timer? _positionTimer;

  String get server => SecureConfig.get('RETICULUM_SERVER', fallback: 'api.dharmakendra.com');

  // ── Phase 1: Socket + Channels ──────────────────────

  Future<void> connect([String? hubId]) async {
    error.value = null;
    _hubId = hubId ?? SecureConfig.get('HUB_ID', fallback: 'default');
    
    try {
      if (Get.isRegistered<RealtimeCommunicationService>()) {
        RealtimeCommunicationService.to.joinSanghaVoiceChannel(_hubId);
      }
    } catch (_) {}

    connectionState.value = 'connecting';

    final protocol = (server.contains('localhost') || server.contains('127.0.0.1') || server.contains('10.0.2.2')) ? 'ws' : 'wss';
    final socketUrl = '$protocol://$server/socket';
    Get.log('[HUB] Connecting socket: $socketUrl');

    try {
      _socket = PhoenixSocket(socketUrl);
      await _socket!.connect();
      connected.value = true;
      connectionState.value = 'socket_connected';
      Get.log('[HUB] Socket connected');
    } catch (e) {
      error.value = 'Socket connect failed: $e';
      connected.value = false;
      connectionState.value = 'disconnected';
      return;
    }

    await _joinRetChannel();
    await _joinHubChannel();
  }

  Future<void> _joinRetChannel() async {
    Get.log('[HUB] Joining ret channel');
    try {
      _retChannel = _socket!.addChannel(topic: 'ret', parameters: {'hub_id': _hubId});
      final push = _retChannel!.join();
      final response = await push.future.timeout(const Duration(seconds: 20));
      Get.log('[HUB] Ret channel joined: ${response.response}');
    } catch (e) {
      Get.log('[HUB] Ret channel join failed (non-fatal): $e');
      // Ret channel failure is non-fatal — continue
    }
  }

  Future<void> _joinHubChannel() async {
    final topic = 'hub:$_hubId';
    connectionState.value = 'joining_hub';

    final params = {
      'profile': {
        'displayName': 'Pilgrim',
        'avatarId': null,
      },
      'push_subscription_endpoint': null,
      'auth_token': null,
      'perms_token': null,
      'context': {
        'mobile': true,
        'embed': false,
        'hmd': false,
      },
      'hub_invite_id': null,
    };

    _hubChannel = _socket!.addChannel(topic: topic, parameters: params);

    _setupPresence();
    _setupNafListeners();
    _setupMessageListener();
    _setupHubRefreshListener();

    Get.log('[HUB] Joining $topic');
    final hubPush = _hubChannel!.join();

    try {
      final response = await hubPush.future.timeout(const Duration(seconds: 30));
      final data = response.response as Map<String, dynamic>? ?? {};

      _sessionId = data['session_id'] as String? ?? const Uuid().v4();
      _sessionToken = data['session_token'] as String? ?? '';
      _permsToken = data['perms_token'] as String? ?? '';
      final hubs = data['hubs'] as List? ?? [];

      Get.log('[HUB] Joined! session=$_sessionId, ${hubs.length} hub(s)');

      if (hubs.isNotEmpty && hubs[0] is Map<String, dynamic>) {
        _hubMeta = hubs[0] as Map<String, dynamic>;
        final dialogHost = _hubMeta!['host'] as String?;
        final dialogPort = _hubMeta!['port'] as int?;
        final turnServers = _hubMeta!['turn'] as List?;

        if (dialogHost != null && dialogPort != null) {
          connectionState.value = 'hub_joined';
          _connectProtoo(dialogHost, dialogPort, turnServers);
        } else {
          Get.log('[HUB] No dialog host/port in hub data');
          connectionState.value = 'hub_joined';
        }
      }

      joined.value = true;
      connectionState.value = 'hub_joined';

      // Send entry events
      _sendEntryEvents();
    } on TimeoutException {
      error.value = 'Hub channel timed out (30s)\nServer: $server\nHub: $_hubId';
      connected.value = false;
      connectionState.value = 'disconnected';
    } catch (e) {
      error.value = 'Hub channel error: $e';
      connected.value = false;
      connectionState.value = 'disconnected';
    }
  }

  void _sendEntryEvents() {
    if (_hubChannel == null) return;
    Get.log('[HUB] Sending entry events');
    _hubChannel!.push('events:entering', {});
    _hubChannel!.push('events:entered', {
      'initialOccupantCount': participants.length,
      'entryDisplayType': 'Phone',
      'userAgent': 'Flutter/Dart',
    });
  }

  void _setupHubRefreshListener() {
    _hubRefreshSub = _hubChannel!.messages
        .where((msg) => msg.event.value == 'hub_refresh')
        .listen((msg) {
      Get.log('[HUB] Hub refresh received');
      final payload = msg.payload as Map<String, dynamic>?;
      if (payload != null) {
        // Reload hub data if scene/settings changed
        final hubs = payload['hubs'] as List?;
        if (hubs != null && hubs.isNotEmpty) {
          _hubMeta = hubs[0] as Map<String, dynamic>?;
        }
      }
    });
  }

  // ── Presence ────────────────────────────────────────

  void _setupPresence() {
    _presence = PhoenixPresence(channel: _hubChannel!)
      ..onJoin = (key, current, joinedPresence) {
        final meta = joinedPresence.metas.isNotEmpty
            ? joinedPresence.metas.first.data
            : <String, dynamic>{};
        participants[key] = HubParticipant.fromPresence(key, meta);
        _rebuildParticipantList();
        Get.log('[HUB] Presence join: $key (${participants.length} total)');
      }
      ..onLeave = (key, current, leftPresence) {
        participants.remove(key);
        _rebuildParticipantList();
        Get.log('[HUB] Presence leave: $key (${participants.length} total)');
      };
  }

  // ── NAF ─────────────────────────────────────────────

  void _setupNafListeners() {
    _nafSub = _hubChannel!.messages
        .where((msg) => msg.event.value == 'naf')
        .listen((msg) => _handleNaf(msg.payload as Map<String, dynamic>? ?? {}));

    _nafrSub = _hubChannel!.messages
        .where((msg) => msg.event.value == 'nafr')
        .listen((msg) => _handleNafr(msg.payload as Map<String, dynamic>? ?? {}));
  }

  void _setupMessageListener() {
    _messageSub = _hubChannel!.messages
        .where((msg) => msg.event.value == 'message')
        .listen((msg) {
      final payload = msg.payload as Map<String, dynamic>? ?? {};
      if (payload['type'] == 'chat') {
        chatMessages.add(HubChatMessage.fromPayload(
          payload,
          Map<String, HubParticipant>.from(participants),
        ));
      }
    });
  }

  void _handleNaf(Map<String, dynamic> payload) {
    final dataType = payload['dataType'] as String? ?? '';
    if (dataType == 'um') {
      final d = (payload['data'] as Map<String, dynamic>? ?? {})['d'] as List? ?? [];
      for (final item in d) {
        _applyEntityUpdate(item as Map<String, dynamic>);
      }
    } else if (dataType == 'u') {
      _applyEntityUpdate(payload);
    } else if (dataType == 'nn') {
      final data = payload['data'] as Map<String, dynamic>? ?? {};
      for (final item in (data['creates'] as List? ?? [])) {
        final entity = HubEntity.fromNafCreate(item as Map<String, dynamic>);
        if (entity.owner != _sessionId) entities[entity.nid] = entity;
      }
      for (final item in (data['updates'] as List? ?? [])) {
        final updateMap = item as Map<String, dynamic>;
        final nid = updateMap['nid'] as String? ?? '';
        final updateData = updateMap['data'] as Map<String, dynamic>? ?? {};
        if (entities.containsKey(nid)) {
          entities[nid] = _applyComponentUpdate(entities[nid]!, updateData);
        }
      }
      for (final nid in (data['deletes'] as List? ?? [])) {
        entities.remove(nid.toString());
      }
    } else if (dataType == 'r') {
      final data = payload['data'] as Map<String, dynamic>? ?? {};
      if (data.containsKey('d')) {
        for (final nid in data['d'] as List) {
          entities.remove(nid.toString());
        }
      }
      if (data.containsKey('networkId')) {
        entities.remove(data['networkId'].toString());
      }
    }
  }

  void _handleNafr(Map<String, dynamic> payload) {
    final nafStr = payload['naf'] as String? ?? '';
    if (nafStr.isEmpty) return;
    try {
      _handleNaf(jsonDecode(nafStr) as Map<String, dynamic>);
    } catch (_) {}
  }

  void _applyEntityUpdate(Map<String, dynamic> data) {
    final nid = data['networkId'] as String? ?? '';
    if (nid.isEmpty) return;
    if (entities.containsKey(nid)) {
      final comps = data['components'] as Map<String, dynamic>? ?? {};
      entities[nid] = _applyComponentUpdate(entities[nid]!, comps);
    } else {
      entities[nid] = HubEntity.fromNafUpdate(data);
    }
  }

  HubEntity _applyComponentUpdate(HubEntity entity, Map<String, dynamic> comps) {
    final posData = comps['position'] as Map<String, dynamic>?;
    final rotData = comps['rotation'] as Map<String, dynamic>?;
    var pos = entity.position;
    var rot = entity.rotation;
    if (posData != null) {
      pos = Vector3(
        (posData['x'] as num?)?.toDouble() ?? pos.x,
        (posData['y'] as num?)?.toDouble() ?? pos.y,
        (posData['z'] as num?)?.toDouble() ?? pos.z,
      );
    }
    if (rotData != null) {
      rot = Vector3(
        (rotData['x'] as num?)?.toDouble() ?? rot.x,
        (rotData['y'] as num?)?.toDouble() ?? rot.y,
        (rotData['z'] as num?)?.toDouble() ?? rot.z,
      );
    }
    return entity.copyWith(position: pos, rotation: rot);
  }

  // ── Protoo (WebRTC signaling) ──────────────────────

  void _connectProtoo(String host, int port, List? turnServers) {
    final protocol = (host.contains('localhost') || host.contains('127.0.0.1') || host.contains('10.0.2.2')) ? 'ws' : 'wss';
    final wsUrl = '$protocol://$host:$port?roomId=$_hubId&peerId=$_sessionId';
    Get.log('[HUB] Protoo connecting: $wsUrl');

    WebSocket.connect(wsUrl).then((ws) {
      _protooWs = ws;
      _protooConnected = true;
      connectionState.value = 'dialog_connected';
      Get.log('[HUB] Protoo connected');

      _protooWs!.listen(
        (raw) => _handleProtooMessage(raw as String),
        onError: (e) {
          Get.log('[HUB] Protoo error: $e');
          _protooConnected = false;
        },
        onDone: () {
          Get.log('[HUB] Protoo closed');
          _protooConnected = false;
          connectionState.value = joined.value ? 'hub_joined' : 'disconnected';
        },
      );

      // Start mediasoup handshake
      _startMediasoupHandshake();
    }).catchError((e) {
      Get.log('[HUB] Protoo connection failed: $e');
      connectionState.value = 'hub_joined';
    });
  }

  // ── Mediasoup Handshake ─────────────────────────────

  Future<void> _startMediasoupHandshake() async {
    try {
      // 1. Get router RTP capabilities
      final capsResponse = await _protooRequest('getRouterRtpCapabilities', {});
      _routerRtpCapabilities = capsResponse;
      Get.log('[HUB] Got router RTP capabilities');

      // 2. Create send transport
      final sendTransportInfo = await _protooRequest('createWebRtcTransport', {
        'producing': true,
        'consuming': false,
      });
      Get.log('[HUB] Send transport created: ${sendTransportInfo['id']}');

      // 3. Create recv transport
      final recvTransportInfo = await _protooRequest('createWebRtcTransport', {
        'producing': false,
        'consuming': true,
      });
      Get.log('[HUB] Recv transport created: ${recvTransportInfo['id']}');

      // 4. Join mediasoup room
      await _protooRequest('join', {
        'displayName': 'Pilgrim',
        'device': {'flag': 'flutter', 'name': 'Flutter', 'version': '1.0.0'},
        'rtpCapabilities': _routerRtpCapabilities,
        'token': _permsToken,
      });
      Get.log('[HUB] Mediasoup join OK');

      onDialogConnected?.call();
    } catch (e) {
      Get.log('[HUB] Mediasoup handshake failed: $e');
    }
  }

  // ── Protoo Request/Response ─────────────────────────

  Future<Map<String, dynamic>> _protooRequest(String method, Map<String, dynamic> data) async {
    if (_protooWs == null) {
      throw StateError('Protoo WebSocket not connected');
    }

    _protooReqId++;
    final id = _protooReqId;
    final completer = Completer<Map<String, dynamic>>();
    _pendingRequests[id] = completer;

    final msg = jsonEncode({
      'request': true,
      'id': id,
      'method': method,
      'data': data,
    });

    _protooWs!.add(msg);
    Get.log('[HUB] Protoo request: $method (id=$id)');

    return completer.future.timeout(const Duration(seconds: 15), onTimeout: () {
      _pendingRequests.remove(id);
      throw TimeoutException('Protoo request "$method" timed out');
    });
  }

  void _protooNotify(String method, Map<String, dynamic> data) {
    if (_protooWs == null) return;
    _protooWs!.add(jsonEncode({
      'notification': true,
      'method': method,
      'data': data,
    }));
  }

  void _handleProtooMessage(String raw) {
    try {
      final msg = jsonDecode(raw) as Map<String, dynamic>;

      // Response to a request
      if (msg.containsKey('id')) {
        final id = msg['id'] as int;
        final completer = _pendingRequests.remove(id);
        if (completer != null) {
          if (msg['ok'] == true) {
            final data = msg['data'] as Map<String, dynamic>? ?? {};
            completer.complete(data);
            Get.log('[HUB] Protoo response ok: id=$id');
          } else if (msg['error'] == true) {
            final reason = msg['errorReason'] as String? ?? 'unknown';
            completer.completeError(Exception('Protoo error: $reason'));
            Get.log('[HUB] Protoo response error: id=$id reason=$reason');
          }
        }
        return;
      }

      // Notification from server
      if (msg['notification'] == true) {
        final method = msg['method'] as String? ?? '';
        final data = msg['data'] as Map<String, dynamic>? ?? {};
        _handleProtooNotification(method, data);
        return;
      }
    } catch (e) {
      Get.log('[HUB] Protoo parse error: $e');
    }
  }

  void _handleProtooNotification(String method, Map<String, dynamic> data) {
    Get.log('[HUB] Protoo notification: $method');

    switch (method) {
      case 'newConsumer':
        _handleNewConsumer(data);
        break;
      case 'newProducer':
        // Another peer started producing
        break;
      case 'consumerClosed':
        _handleConsumerClosed(data);
        break;
      case 'producerClosed':
        _handleProducerClosed(data);
        break;
      case 'downlinkBwe':
        // Bandwidth estimation update
        break;
      default:
        Get.log('[HUB] Unhandled notification: $method');
    }
  }

  void _handleNewConsumer(Map<String, dynamic> data) {
    final consumerId = data['id'] as String? ?? '';
    final producerId = data['producerId'] as String? ?? '';
    final kind = data['kind'] as String? ?? '';
    final peerId = data['appData']?['peerId'] as String? ?? '';

    Get.log('[HUB] New consumer: id=$consumerId kind=$kind peer=$peerId');

    _consumers[consumerId] = {
      'id': consumerId,
      'producerId': producerId,
      'kind': kind,
      'peerId': peerId,
    };

    // Resume the consumer
    _protooNotify('resumeConsumer', {'consumerId': consumerId});

    // Notify media controller about new remote track
    onRemoteTrack?.call(peerId, consumerId, kind, data);
  }

  void _handleConsumerClosed(Map<String, dynamic> data) {
    final consumerId = data['consumerId'] as String? ?? '';
    final consumer = _consumers.remove(consumerId);
    if (consumer != null) {
      final peerId = consumer['peerId'] as String? ?? '';
      Get.log('[HUB] Consumer closed: $consumerId peer=$peerId');
      onRemoteTrackRemoved?.call(peerId, consumerId);
    }
  }

  void _handleProducerClosed(Map<String, dynamic> data) {
    final producerId = data['producerId'] as String? ?? '';
    _producers.removeWhere((key, value) => value['id'] == producerId);
    Get.log('[HUB] Producer closed: $producerId');
  }

  // ── Produce (send local tracks) ────────────────────

  Future<String?> produce(dynamic track, String kind, String mediaTag) async {
    if (_protooWs == null || !_protooConnected) return null;

    final rtpParameters = _buildRtpParameters(kind, mediaTag);

    try {
      final response = await _protooRequest('produce', {
        'kind': kind,
        'rtpParameters': rtpParameters,
        'appData': {'mediaTag': mediaTag},
      });

      final producerId = response['id'] as String?;
      if (producerId != null) {
        _producers[mediaTag] = {
          'id': producerId,
          'kind': kind,
        };
        Get.log('[HUB] Produced $kind: producerId=$producerId tag=$mediaTag');
      }
      return producerId;
    } catch (e) {
      Get.log('[HUB] Produce failed: $e');
      return null;
    }
  }

  Future<void> pauseProducer(String mediaTag) async {
    final producer = _producers[mediaTag];
    if (producer == null) return;
    _protooNotify('pauseProducer', {'producerId': producer['id']});
  }

  Future<void> resumeProducer(String mediaTag) async {
    final producer = _producers[mediaTag];
    if (producer == null) return;
    _protooNotify('resumeProducer', {'producerId': producer['id']});
  }

  Future<void> closeProducer(String mediaTag) async {
    final producer = _producers.remove(mediaTag);
    if (producer == null) return;
    _protooNotify('closeProducer', {'producerId': producer['id']});
  }

  Map<String, dynamic> _buildRtpParameters(String kind, String mediaTag) {
    if (kind == 'audio') {
      return {
        'mid': '0',
        'codecs': [
          {
            'mimeType': 'audio/opus',
            'payloadType': 111,
            'clockRate': 48000,
            'channels': 2,
            'parameters': {'usedtx': '1', 'stereo': '0'},
          }
        ],
        'headerExtensions': [
          {'uri': 'urn:ietf:params:rtp-hdrext:sdes:mid', 'id': 1},
        ],
      };
    } else {
      return {
        'mid': '1',
        'codecs': [
          {
            'mimeType': 'video/VP8',
            'payloadType': 96,
            'clockRate': 90000,
            'parameters': {},
          }
        ],
        'encodings': [
          {'maxBitrate': 2500000},
        ],
        'headerExtensions': [
          {'uri': 'urn:ietf:params:rtp-hdrext:sdes:mid', 'id': 1},
          {'uri': 'urn:3gpp:video-orientation', 'id': 4},
        ],
      };
    }
  }

  // ── Client actions ────────────────────────────────

  void sendPosition(Vector3 position, double yaw) {
    if (_hubChannel == null || !joined.value) return;
    localPosition.value = position;
    localRotation.value = yaw;
    _hubChannel!.push('naf', {
      'dataType': 'um',
      'data': {
        'd': [
          {
            'networkId': 'avatar-$_sessionId',
            'owner': _sessionId,
            'template': '#remote-avatar',
            'components': {
              'position': {'x': position.x, 'y': 1.6, 'z': position.z},
              'rotation': {'x': 0, 'y': yaw, 'z': 0},
            },
          },
        ],
      },
    });
  }

  void startPositionSync() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      sendPosition(localPosition.value, localRotation.value);
    });
  }

  void stopPositionSync() {
    _positionTimer?.cancel();
    _positionTimer = null;
  }

  void sendChat(String text) {
    if (_hubChannel == null || !joined.value) return;
    _hubChannel!.push('message', {'body': text, 'type': 'chat'});
  }

  void moveLocal(double dx, double dz) {
    final pos = localPosition.value;
    localPosition.value = Vector3(pos.x + dx, 0, pos.z + dz);
    _mirrorPositionToGlobalWorld();
  }

  void setLocalRotation(double yaw) {
    localRotation.value = yaw;
    _mirrorPositionToGlobalWorld();
  }

  void _mirrorPositionToGlobalWorld() {
    try {
      if (!Get.isRegistered<RealtimeCommunicationService>()) return;
      final rcs = RealtimeCommunicationService.to;
      final city = rcs.activeWorldCity.value;
      final pos = localPosition.value;
      final ll = SacredTimeService.local3dToLatLon(city, pos.x, pos.z);
      rcs.updateLocation(
        ll.lat,
        ll.lon,
        alt: pos.y,
        mode: '2d',
        x: pos.x,
        y: pos.y,
        z: pos.z,
        yaw: localRotation.value,
        city: city,
        isVirtual: true,
        animState: 'walk',
      );
    } catch (_) {}
  }

  void _rebuildParticipantList() {
    participantList.value = participants.values.toList();
  }

  Future<void> disconnect() async {
    try {
      if (Get.isRegistered<RealtimeCommunicationService>()) {
        RealtimeCommunicationService.to.leaveSanghaVoiceChannel();
      }
    } catch (_) {}
    stopPositionSync();
    _nafSub?.cancel();
    _nafrSub?.cancel();
    _messageSub?.cancel();
    _hubRefreshSub?.cancel();
    _presence?.dispose();
    _presence = null;
    _retChannel?.leave();
    _retChannel = null;
    _hubChannel?.leave();
    _hubChannel = null;
    _socket?.dispose();
    _socket = null;
    await _protooWs?.close();
    _protooWs = null;
    _protooConnected = false;
    _pendingRequests.clear();
    _producers.clear();
    _consumers.clear();
    _routerRtpCapabilities = null;
    _hubMeta = null;
    connected.value = false;
    joined.value = false;
    connectionState.value = 'disconnected';
    participants.clear();
    entities.clear();
    chatMessages.clear();
    _sessionId = '';
    _sessionToken = '';
    _permsToken = '';
  }

  @override
  void onClose() {
    disconnect();
    super.onClose();
  }
}
