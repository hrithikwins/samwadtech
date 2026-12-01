import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:get/get.dart' hide navigator;
import '../../modules/auth/controllers/auth_controller.dart';
import '../../core/constants/dharma_roles.dart';
import 'realtime_communication_service.dart';

/// Shared WatchPartyChannel WebRTC Audio Bridge for Dharma Kendra Flutter App.
/// Matches the signaling contract of Next.js `hooks/use-webrtc.ts` and
/// MayaJagat 3D `WebRTCRoomManager` (`currentUserId.compareTo(peerId) > 0`).
class WatchPartyWebRTCService extends GetxService {
  static WatchPartyWebRTCService get to => Get.find();

  static const Map<String, dynamic> _rtcConfig = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
    ],
    'sdpSemantics': 'unified-plan',
  };

  final RxBool isJoined = false.obs;
  final RxString activeRoomCode = ''.obs;
  final RxBool isMicOn = false.obs;
  final RxBool isDeafened = false.obs;
  final RxBool isSpeaking = false.obs;
  final RxDouble voiceLevel = 0.0.obs;
  final RxMap<String, Map<String, dynamic>> peers = <String, Map<String, dynamic>>{}.obs;

  final Map<String, RTCPeerConnection> _peerConnections = {};
  final Map<String, List<RTCIceCandidate>> _pendingIce = {};
  final Map<String, MediaStream> _remoteStreams = {};
  MediaStream? _localStream;
  Worker? _signalWorker;
  Worker? _connWorker;

  static bool shouldInitiate(String localUserId, String targetUserId) {
    return localUserId.compareTo(targetUserId) > 0;
  }

  String get _localUserId {
    if (Get.isRegistered<AuthController>()) {
      return Get.find<AuthController>().currentUserId;
    }
    return 'flutter_guest';
  }

  String get _localName {
    if (Get.isRegistered<AuthController>()) {
      final n = Get.find<AuthController>().currentUser.value?.name.trim() ?? '';
      if (n.isNotEmpty) return n;
    }
    return 'Pilgrim';
  }

  String get _localRole {
    if (Get.isRegistered<AuthController>()) {
      return DharmaRoles.toGameRole(Get.find<AuthController>().currentUser.value?.role);
    }
    return 'DEVOTEE';
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<RealtimeCommunicationService>()) {
      final rcs = RealtimeCommunicationService.to;
      _signalWorker = ever<Map<String, dynamic>?>(rcs.lastWatchPartySignal, (msg) {
        if (msg != null) _handleChannelSignal(msg);
      });
      _connWorker = ever<bool>(rcs.socketConnected, (connected) {
        if (connected && isJoined.value && activeRoomCode.value.isNotEmpty) {
          _pushJoinSignals(rcs, activeRoomCode.value);
        }
      });
    }
  }

  void _pushJoinSignals(RealtimeCommunicationService rcs, String roomCode) {
    rcs.joinWatchPartyChannel(roomCode, {
      'name': _localName,
      'clientType': 'flutter_2d',
      'role': _localRole,
      'isMicOn': isMicOn.value,
    });
    rcs.pushWatchParty(roomCode, 'webrtc_peer_join', {
      'name': _localName,
      'isMicOn': isMicOn.value,
      'isCamOn': false,
      'isScreenOn': false,
      'clientType': 'flutter_2d',
      'role': _localRole,
    });
  }

  Future<void> joinRoom(String roomCode) async {
    final normalized = roomCode.trim().toUpperCase();
    if (normalized.isEmpty) return;
    if (isJoined.value && activeRoomCode.value != normalized) {
      await leaveRoom();
    }

    activeRoomCode.value = normalized;
    isJoined.value = true;
    peers.clear();

    await _ensureLocalAudioStream();

    if (Get.isRegistered<RealtimeCommunicationService>()) {
      _pushJoinSignals(RealtimeCommunicationService.to, normalized);
    }
  }

  Future<void> _ensureLocalAudioStream() async {
    if (_localStream != null) return;
    try {
      _localStream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': false,
      });
      for (final t in _localStream!.getAudioTracks()) {
        t.enabled = isMicOn.value;
      }
    } catch (e) {
      debugPrint('[WatchPartyWebRTC] Microphone capture unavailable: $e');
    }
  }

  Future<void> toggleMic() async {
    isMicOn.value = !isMicOn.value;
    if (_localStream == null && isMicOn.value) {
      await _ensureLocalAudioStream();
    }
    if (_localStream != null) {
      for (final track in _localStream!.getAudioTracks()) {
        track.enabled = isMicOn.value;
      }
    }
    isSpeaking.value = isMicOn.value;
    voiceLevel.value = isMicOn.value ? 0.55 : 0.0;

    if (isJoined.value && Get.isRegistered<RealtimeCommunicationService>()) {
      final rcs = RealtimeCommunicationService.to;
      rcs.pushWatchParty(activeRoomCode.value, 'webrtc_media_state', {
        'isMicOn': isMicOn.value,
        'isCamOn': false,
        'isScreenOn': false,
        'clientType': 'flutter_2d',
        'role': _localRole,
      });
      rcs.pushWatchParty(activeRoomCode.value, 'webrtc_voice_activity', {
        'name': _localName,
        'isSpeaking': isSpeaking.value,
        'audioLevel': voiceLevel.value,
        'clientType': 'flutter_2d',
        'role': _localRole,
      });
    }
  }

  void toggleDeafen() {
    isDeafened.value = !isDeafened.value;
    for (final stream in _remoteStreams.values) {
      for (final track in stream.getAudioTracks()) {
        track.enabled = !isDeafened.value;
      }
    }
  }

  Future<void> leaveRoom() async {
    final code = activeRoomCode.value;
    if (code.isNotEmpty && Get.isRegistered<RealtimeCommunicationService>()) {
      RealtimeCommunicationService.to.pushWatchParty(code, 'webrtc_peer_leave', {});
      RealtimeCommunicationService.to.leaveWatchPartyChannel(code);
    }

    for (final pc in _peerConnections.values) {
      try {
        await pc.close();
      } catch (_) {}
    }
    _peerConnections.clear();
    _pendingIce.clear();
    for (final stream in _remoteStreams.values) {
      try {
        await stream.dispose();
      } catch (_) {}
    }
    _remoteStreams.clear();

    if (_localStream != null) {
      try {
        for (final t in _localStream!.getTracks()) {
          await t.stop();
        }
        await _localStream!.dispose();
      } catch (_) {}
      _localStream = null;
    }

    isJoined.value = false;
    isMicOn.value = false;
    isSpeaking.value = false;
    voiceLevel.value = 0.0;
    activeRoomCode.value = '';
    peers.clear();
  }

  @visibleForTesting
  Future<void> handleSignalForTest(Map<String, dynamic> msg) => _handleChannelSignal(msg);

  Future<void> _handleChannelSignal(Map<String, dynamic> msg) async {
    if (!isJoined.value) return;
    final topic = msg['topic']?.toString() ?? '';
    if (topic != 'watch_party:${activeRoomCode.value}') return;
    final event = msg['event']?.toString() ?? '';
    final payload = (msg['payload'] is Map<String, dynamic>)
        ? msg['payload'] as Map<String, dynamic>
        : Map<String, dynamic>.from(msg['payload'] as Map? ?? {});
    final selfId = _localUserId;

    switch (event) {
      case 'presence_state':
        payload.forEach((uid, entry) {
          if (uid == selfId) return;
          final metas = (entry is Map) ? (entry['metas'] as List?) : null;
          final meta = (metas != null && metas.isNotEmpty && metas.first is Map)
              ? Map<String, dynamic>.from(metas.first as Map)
              : <String, dynamic>{};
          _registerPeer(uid, meta);
        });
        break;

      case 'presence_diff':
        final leaves = payload['leaves'] as Map?;
        leaves?.keys.forEach((uid) => _removePeer(uid.toString()));
        final joins = payload['joins'] as Map?;
        joins?.forEach((uid, entry) {
          if (uid.toString() == selfId) return;
          final metas = (entry is Map) ? (entry['metas'] as List?) : null;
          final meta = (metas != null && metas.isNotEmpty && metas.first is Map)
              ? Map<String, dynamic>.from(metas.first as Map)
              : <String, dynamic>{};
          _registerPeer(uid.toString(), meta);
        });
        break;

      case 'webrtc_peer_join':
        final uid = payload['user_id']?.toString() ?? '';
        if (uid.isEmpty || uid == selfId) return;
        _registerPeer(uid, payload);
        if (Get.isRegistered<RealtimeCommunicationService>()) {
          RealtimeCommunicationService.to.pushWatchParty(
            activeRoomCode.value,
            'webrtc_peer_welcome',
            {
              'target': uid,
              'isMicOn': isMicOn.value,
              'isCamOn': false,
              'isScreenOn': false,
              'clientType': 'flutter_2d',
              'role': _localRole,
            },
          );
        }
        if (shouldInitiate(selfId, uid)) {
          await _initiateOffer(uid);
        }
        break;

      case 'webrtc_peer_welcome':
        final target = payload['target']?.toString() ?? '';
        if (target.isNotEmpty && target != selfId) return;
        final fromId = payload['from']?.toString() ?? '';
        if (fromId.isEmpty || fromId == selfId) return;
        _registerPeer(fromId, payload);
        if (shouldInitiate(selfId, fromId)) {
          await _initiateOffer(fromId);
        }
        break;

      case 'webrtc_peer_leave':
        final uid = payload['user_id']?.toString() ?? '';
        if (uid.isNotEmpty) _removePeer(uid);
        break;

      case 'webrtc_media_state':
      case 'webrtc_voice_activity':
        final uid = payload['user_id']?.toString() ?? '';
        if (uid.isEmpty || uid == selfId) return;
        final cur = Map<String, dynamic>.from(peers[uid] ?? {'user_id': uid});
        if (payload.containsKey('isMicOn')) cur['isMicOn'] = payload['isMicOn'] == true;
        if (payload.containsKey('isSpeaking')) cur['isSpeaking'] = payload['isSpeaking'] == true;
        if (payload.containsKey('audioLevel')) {
          cur['audioLevel'] = (payload['audioLevel'] as num?)?.toDouble() ?? 0.0;
        }
        if (payload.containsKey('clientType')) cur['clientType'] = payload['clientType'];
        if (payload.containsKey('role')) cur['role'] = payload['role'];
        peers[uid] = cur;
        break;

      case 'webrtc_signal':
        await _handleWebRTCSignal(payload);
        break;
    }
  }

  void _registerPeer(String uid, Map<String, dynamic> meta) {
    final existing = peers[uid] ?? <String, dynamic>{};
    peers[uid] = {
      'user_id': uid,
      'name': meta['name']?.toString() ?? existing['name'] ?? 'Seeker',
      'clientType': meta['clientType']?.toString() ?? existing['clientType'] ?? 'web',
      'role': meta['role']?.toString() ?? existing['role'] ?? 'DEVOTEE',
      'isMicOn': meta['isMicOn'] == true || existing['isMicOn'] == true,
      'isSpeaking': meta['isSpeaking'] == true,
      'audioLevel': (meta['audioLevel'] as num?)?.toDouble() ?? 0.0,
      'isInitiator': shouldInitiate(_localUserId, uid),
    };
  }

  Future<void> _removePeer(String uid) async {
    peers.remove(uid);
    _pendingIce.remove(uid);
    final pc = _peerConnections.remove(uid);
    if (pc != null) {
      try {
        await pc.close();
      } catch (_) {}
    }
    final stream = _remoteStreams.remove(uid);
    if (stream != null) {
      try {
        await stream.dispose();
      } catch (_) {}
    }
  }

  Future<RTCPeerConnection?> _getOrCreatePeerConnection(String peerId) async {
    if (_peerConnections.containsKey(peerId)) return _peerConnections[peerId];
    try {
      final pc = await createPeerConnection(_rtcConfig);
      if (_localStream != null) {
        for (final track in _localStream!.getAudioTracks()) {
          await pc.addTrack(track, _localStream!);
        }
      }
      pc.onIceCandidate = (candidate) {
        if (candidate.candidate != null && Get.isRegistered<RealtimeCommunicationService>()) {
          RealtimeCommunicationService.to.pushWatchParty(
            activeRoomCode.value,
            'webrtc_signal',
            {
              'target': peerId,
              'type': 'candidate',
              'candidate': candidate.toMap(),
            },
          );
        }
      };
      pc.onTrack = (event) {
        if (event.streams.isNotEmpty) {
          final stream = event.streams.first;
          _remoteStreams[peerId] = stream;
          for (final t in stream.getAudioTracks()) {
            t.enabled = !isDeafened.value;
          }
        }
      };
      _peerConnections[peerId] = pc;
      return pc;
    } catch (e) {
      debugPrint('[WatchPartyWebRTC] RTCPeerConnection failed: $e');
      return null;
    }
  }

  Future<void> _initiateOffer(String peerId) async {
    final pc = await _getOrCreatePeerConnection(peerId);
    if (pc == null) return;
    try {
      final offer = await pc.createOffer({'offerToReceiveAudio': true, 'offerToReceiveVideo': false});
      await pc.setLocalDescription(offer);
      if (Get.isRegistered<RealtimeCommunicationService>()) {
        RealtimeCommunicationService.to.pushWatchParty(activeRoomCode.value, 'webrtc_signal', {
          'target': peerId,
          'type': 'offer',
          'sdp': {'sdp': offer.sdp, 'type': offer.type},
        });
      }
    } catch (e) {
      debugPrint('[WatchPartyWebRTC] createOffer failed: $e');
    }
  }

  Future<void> _handleWebRTCSignal(Map<String, dynamic> payload) async {
    final target = payload['target']?.toString() ?? '';
    if (target.isNotEmpty && target != _localUserId) return;
    final fromId = payload['from']?.toString() ?? '';
    if (fromId.isEmpty || fromId == _localUserId) return;

    final sigType = payload['type']?.toString() ?? '';
    final pc = await _getOrCreatePeerConnection(fromId);
    if (pc == null) return;

    try {
      if (sigType == 'offer') {
        final rawSdp = payload['sdp'];
        final sdpStr = rawSdp is Map ? rawSdp['sdp']?.toString() : rawSdp?.toString();
        if (sdpStr == null) return;
        await pc.setRemoteDescription(RTCSessionDescription(sdpStr, 'offer'));
        await _flushPendingIce(fromId, pc);
        final answer = await pc.createAnswer({'offerToReceiveAudio': true, 'offerToReceiveVideo': false});
        await pc.setLocalDescription(answer);
        if (Get.isRegistered<RealtimeCommunicationService>()) {
          RealtimeCommunicationService.to.pushWatchParty(activeRoomCode.value, 'webrtc_signal', {
            'target': fromId,
            'type': 'answer',
            'sdp': {'sdp': answer.sdp, 'type': answer.type},
          });
        }
      } else if (sigType == 'answer') {
        final rawSdp = payload['sdp'];
        final sdpStr = rawSdp is Map ? rawSdp['sdp']?.toString() : rawSdp?.toString();
        if (sdpStr == null) return;
        await pc.setRemoteDescription(RTCSessionDescription(sdpStr, 'answer'));
        await _flushPendingIce(fromId, pc);
      } else if (sigType == 'candidate' && payload['candidate'] is Map) {
        final cMap = Map<String, dynamic>.from(payload['candidate'] as Map);
        final cand = RTCIceCandidate(
          cMap['candidate']?.toString(),
          cMap['sdpMid']?.toString(),
          (cMap['sdpMLineIndex'] as num?)?.toInt(),
        );
        final remoteDesc = await pc.getRemoteDescription();
        if (remoteDesc == null) {
          _pendingIce.putIfAbsent(fromId, () => []).add(cand);
        } else {
          await pc.addCandidate(cand);
        }
      }
    } catch (e) {
      debugPrint('[WatchPartyWebRTC] handleSignal error ($sigType): $e');
    }
  }

  Future<void> _flushPendingIce(String peerId, RTCPeerConnection pc) async {
    final queued = _pendingIce.remove(peerId);
    if (queued == null) return;
    for (final c in queued) {
      try {
        await pc.addCandidate(c);
      } catch (_) {}
    }
  }

  static const double voiceRefDistanceMeters = 5.0;
  static const double voiceRolloffFactor = 1.8;
  static const double voiceClearRadiusMeters = 35.0;
  static const double voiceDumpRadiusMeters = 50.0;
  static const double radarMaxRadiusMeters = 200.0;

  final RxString voiceMode = 'PROXIMITY'.obs; // 'PROXIMITY' | 'SQUAD' | 'OFF'
  final RxMap<String, double> peerSpatialGains = <String, double>{}.obs;

  /// Mirrors Godot ProximityRadiusService.compute_spatial_voice_gain() 1:1.
  static double computeSpatialVoiceGain(
    double distanceMeters, {
    bool isSquadPeer = false,
    String mode = 'PROXIMITY',
  }) {
    final normMode = mode.trim().toUpperCase();
    if (normMode == 'OFF' || normMode == 'MUTE') return 0.0;
    if (isSquadPeer || normMode == 'SQUAD') return 1.0;
    if (distanceMeters <= voiceRefDistanceMeters) return 1.0;
    if (distanceMeters >= voiceDumpRadiusMeters) return 0.0;

    final invGain = voiceRefDistanceMeters /
        (voiceRefDistanceMeters + voiceRolloffFactor * (distanceMeters - voiceRefDistanceMeters));
    if (distanceMeters <= voiceClearRadiusMeters) {
      return invGain.clamp(0.0, 1.0);
    }
    final dumpFactor = (1.0 -
            (distanceMeters - voiceClearRadiusMeters) /
                (voiceDumpRadiusMeters - voiceClearRadiusMeters))
        .clamp(0.0, 1.0);
    return (invGain * dumpFactor).clamp(0.0, 1.0);
  }

  /// Mirrors Flutter SacredController zoom-to-radius formula & Godot ProximityRadiusService.
  static double zoomToRadiusMeters(double centerLat, double zoom) {
    return (40075016.686 * math.cos(centerLat * math.pi / 180.0)) / math.pow(2.0, zoom);
  }

  static Map<String, int> computeNearbyCounts(
    double localX,
    double localZ,
    Iterable<Map<String, dynamic>> remoteStates, {
    double maxRadiusMeters = radarMaxRadiusMeters,
  }) {
    int count2d = 0;
    int count3d = 0;
    int countInVoice = 0;
    for (final st in remoteStates) {
      final rx = (st['x'] as num?)?.toDouble() ?? 0.0;
      final rz = (st['z'] as num?)?.toDouble() ?? 0.0;
      final dist = math.sqrt((rx - localX) * (rx - localX) + (rz - localZ) * (rz - localZ));
      if (dist <= maxRadiusMeters) {
        final mode = (st['mode'] ?? '3d').toString().toLowerCase();
        final ctype = (st['client_type'] ?? '').toString().toLowerCase();
        if (mode == '2d' || ctype == 'flutter_2d') {
          count2d++;
        } else {
          count3d++;
        }
        if (dist <= voiceDumpRadiusMeters) {
          countInVoice++;
        }
      }
    }
    return {
      'total': count2d + count3d,
      'count2d': count2d,
      'count3d': count3d,
      'countInVoiceRadius': countInVoice,
    };
  }

  /// Applies spatial gain and hard distance dumping (>50m) to a remote WebRTC track.
  Future<double> updatePeerSpatialAudio(
    String peerId,
    double distanceMeters, {
    bool isSquadPeer = false,
  }) async {
    final gain = computeSpatialVoiceGain(
      distanceMeters,
      isSquadPeer: isSquadPeer,
      mode: voiceMode.value,
    );
    peerSpatialGains[peerId] = gain;
    final stream = _remoteStreams[peerId];
    if (stream != null) {
      for (final track in stream.getAudioTracks()) {
        final audible = !isDeafened.value && gain > 0.001;
        track.enabled = audible;
        try {
          await Helper.setVolume(audible ? gain : 0.0, track);
        } catch (_) {}
      }
    }
    return gain;
  }

  double meterDistance(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) * math.cos(lat2 * math.pi / 180.0) * math.sin(dLon / 2) * math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  @override
  void onClose() {
    _signalWorker?.dispose();
    _connWorker?.dispose();
    leaveRoom();
    super.onClose();
  }
}
