import 'package:flutter_webrtc/flutter_webrtc.dart' as webrtc;
import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import '../services/hub_service.dart';

class MediaController extends GetxController {
  HubService get _hubService => HubService.to;

  webrtc.MediaStream? _localStream;

  final isMicOn = false.obs;
  final isCamOn = false.obs;
  final isScreenOn = false.obs;

  // Remote streams: peerId -> { consumerId -> MediaStreamTrack }
  final remoteTracks = <String, Map<String, webrtc.MediaStreamTrack>>{}.obs;
  final remoteRenderers = <String, webrtc.RTCVideoRenderer>{}.obs;

  webrtc.MediaStream? get localStream => _localStream;

  @override
  void onInit() {
    super.onInit();
    // Register callbacks with hub service
    _hubService.onRemoteTrack = _onRemoteTrack;
    _hubService.onRemoteTrackRemoved = _onRemoteTrackRemoved;
  }

  Future<void> toggleMic() async {
    if (_localStream == null) {
      await _startLocalStream(audio: true);
      if (_localStream != null) {
        isMicOn.value = true;
        await _produceLocalTrack('audio', 'microphone');
      }
      return;
    }

    if (!isMicOn.value) {
      // Resume audio track
      final audioTracks = _localStream!.getAudioTracks();
      for (final track in audioTracks) {
        track.enabled = true;
      }
      isMicOn.value = true;
      await _hubService.resumeProducer('microphone');
    } else {
      // Pause audio track
      final audioTracks = _localStream!.getAudioTracks();
      for (final track in audioTracks) {
        track.enabled = false;
      }
      isMicOn.value = false;
      await _hubService.pauseProducer('microphone');
    }
  }

  Future<void> toggleCam() async {
    if (_localStream == null) {
      await _startLocalStream(video: true);
      if (_localStream != null) {
        isCamOn.value = true;
        await _produceLocalTrack('video', 'camera');
      }
      return;
    }

    if (!isCamOn.value) {
      await _startLocalStream(video: true);
      isCamOn.value = true;
      await _produceLocalTrack('video', 'camera');
    } else {
      final videoTracks = _localStream!.getVideoTracks();
      for (final track in videoTracks) {
        track.enabled = false;
      }
      isCamOn.value = false;
      await _hubService.pauseProducer('camera');
    }
  }

  Future<void> toggleScreen() async {
    if (!isScreenOn.value) {
      try {
        final screenStream = await webrtc.navigator.mediaDevices.getDisplayMedia({
          'video': {
            'frameRate': 30,
            'width': 1280,
            'height': 720,
          },
          'audio': false,
        });

        final videoTrack = screenStream.getVideoTracks().firstOrNull;
        if (videoTrack != null) {
          await _hubService.produce(videoTrack, 'video', 'screen');
        }

        isScreenOn.value = true;
      } catch (e) {
        Get.log('Screen share failed: $e');
      }
    } else {
      await _hubService.closeProducer('screen');
      isScreenOn.value = false;
    }
  }

  Future<void> _produceLocalTrack(String kind, String mediaTag) async {
    if (_localStream == null || !_hubService.protooConnected) return;

    dynamic track;
    if (kind == 'audio') {
      track = _localStream!.getAudioTracks().firstOrNull;
    } else {
      track = _localStream!.getVideoTracks().firstOrNull;
    }

    if (track != null) {
      await _hubService.produce(track, kind, mediaTag);
    }
  }

  Future<void> _startLocalStream({
    bool audio = false,
    bool video = false,
  }) async {
    try {
      if (audio) {
        final micStatus = await Permission.microphone.request();
        if (!micStatus.isGranted) {
          Get.snackbar('Microphone Required', 'Microphone access is needed for live Satsang/Darshan audio.');
          return;
        }
      }
      if (video) {
        final camStatus = await Permission.camera.request();
        if (!camStatus.isGranted) {
          Get.snackbar('Camera Required', 'Camera access is needed for live video connection.');
          return;
        }
      }

      final constraints = <String, dynamic>{
        'audio': audio
            ? {
                'echoCancellation': true,
                'noiseSuppression': true,
              }
            : false,
        'video': video
            ? {
                'facingMode': 'user',
                'width': 640,
                'height': 480,
                'frameRate': 30,
              }
            : false,
      };

      final stream = await webrtc.navigator.mediaDevices.getUserMedia(constraints);

      if (_localStream == null) {
        _localStream = stream;
      } else {
        if (audio) {
          final audioTracks = stream.getAudioTracks();
          for (final track in audioTracks) {
            _localStream!.addTrack(track);
          }
        }
        if (video) {
          final videoTracks = stream.getVideoTracks();
          for (final track in videoTracks) {
            _localStream!.addTrack(track);
          }
        }
      }
    } catch (e) {
      Get.log('Failed to get local stream: $e');
    }
  }

  // ── Remote Track Management ─────────────────────────

  void _onRemoteTrack(String peerId, String consumerId, String kind, dynamic data) {
    Get.log('[MEDIA] Remote track: peer=$peerId kind=$kind consumer=$consumerId');

    // Create a MediaStream from the consumer track
    // The actual track comes from the mediasoup consumer via Protoo
    // For now, we store the metadata and the UI will render based on presence
    remoteTracks.putIfAbsent(peerId, () => {});
    // Track will be attached when WebRTC delivers it via onTrack callback
  }

  void _onRemoteTrackRemoved(String peerId, String consumerId) {
    Get.log('[MEDIA] Remote track removed: peer=$peerId consumer=$consumerId');

    final peerTracks = remoteTracks[peerId];
    if (peerTracks != null) {
      peerTracks.remove(consumerId);
      if (peerTracks.isEmpty) {
        remoteTracks.remove(peerId);
        _disposeRemoteRenderer(peerId);
      }
    }
  }

  webrtc.RTCVideoRenderer getOrCreateRemoteRenderer(String peerId) {
    if (remoteRenderers.containsKey(peerId)) {
      return remoteRenderers[peerId]!;
    }
    final renderer = webrtc.RTCVideoRenderer();
    renderer.initialize();
    remoteRenderers[peerId] = renderer;
    return renderer;
  }

  void _disposeRemoteRenderer(String peerId) {
    final renderer = remoteRenderers.remove(peerId);
    renderer?.dispose();
  }

  // ── Local Renderer ──────────────────────────────────

  webrtc.RTCVideoRenderer createRenderer() {
    final renderer = webrtc.RTCVideoRenderer();
    renderer.initialize();
    return renderer;
  }

  void attachLocalVideo(webrtc.RTCVideoRenderer renderer) {
    if (_localStream != null) {
      renderer.srcObject = _localStream;
    }
  }

  Future<void> disposeStream() async {
    try {
      // Close all producers first
      await _hubService.closeProducer('microphone');
      await _hubService.closeProducer('camera');
      await _hubService.closeProducer('screen');

      if (_localStream != null) {
        final tracks = _localStream!.getTracks();
        for (final track in tracks) {
          await track.stop();
        }
        _localStream!.dispose();
        _localStream = null;
      }

      // Dispose remote renderers
      for (final renderer in remoteRenderers.values) {
        renderer.dispose();
      }
      remoteRenderers.clear();
      remoteTracks.clear();
    } catch (e) {
      Get.log('Error disposing stream: $e');
    }
    isMicOn.value = false;
    isCamOn.value = false;
    isScreenOn.value = false;
  }

  @override
  void onClose() {
    disposeStream();
    super.onClose();
  }
}
