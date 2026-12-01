import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

enum DeitySoundscape { shiva, vishnu, devi, generic }

/// Manages calm, balanced looping sacred ambient soundscapes and soft tactile
/// cues (walking footsteps, temple bell, duty chime) using pure-Dart synthesized
/// PCM WAV buffers played via `audioplayers`, with comfortable volume ceilings.
class AmbientAudioService extends GetxService {
  static const double maxComfortableVolume = 0.65;
  static const double defaultAmbientVolume = 0.28;
  static const double defaultSfxVolume = 0.24;

  final isPlaying = false.obs;
  final sfxEnabled = true.obs;
  final currentDeity = DeitySoundscape.generic.obs;
  final volume = defaultAmbientVolume.obs;

  final droneLevel = 0.55.obs;
  final chantLevel = 0.35.obs;
  final natureLevel = 0.30.obs;

  AudioPlayer? _ambientPlayer;
  AudioPlayer? _sfxPlayer;
  final Map<DeitySoundscape, Uint8List> _ambientCache = {};
  Uint8List? _footstepWav;
  Uint8List? _bellWav;
  Uint8List? _chimeWav;

  int _lastStepMs = 0;
  @visibleForTesting
  int footstepPlayCount = 0;
  @visibleForTesting
  int bellPlayCount = 0;

  Future<AmbientAudioService> init() async {
    return this;
  }

  AudioPlayer _ensureAmbientPlayer() {
    _ambientPlayer ??= AudioPlayer(playerId: 'dharma_ambient_loop');
    return _ambientPlayer!;
  }

  AudioPlayer _ensureSfxPlayer() {
    _sfxPlayer ??= AudioPlayer(playerId: 'dharma_sacred_sfx');
    return _sfxPlayer!;
  }

  void setVolume(double newVolume) {
    final clamped = newVolume.clamp(0.0, maxComfortableVolume);
    volume.value = clamped;
    if (_ambientPlayer != null) {
      unawaited(_safeCall(() => _ambientPlayer!.setVolume(clamped)));
    }
  }

  void togglePlayback() {
    isPlaying.value = !isPlaying.value;
    if (isPlaying.value) {
      _startSynth();
    } else {
      _stopSynth();
    }
  }

  void setDeity(DeitySoundscape deity) {
    currentDeity.value = deity;
    if (isPlaying.value) {
      _updateLayers();
    }
  }

  void _startSynth() {
    final wav = _ambientWavForDeity(currentDeity.value);
    unawaited(_safeCall(() async {
      final player = _ensureAmbientPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(volume.value.clamp(0.0, maxComfortableVolume));
      await player.play(BytesSource(wav, mimeType: 'audio/wav'));
    }));
  }

  void _stopSynth() {
    if (_ambientPlayer == null) return;
    unawaited(_safeCall(() => _ambientPlayer!.stop()));
  }

  void _updateLayers() {
    if (!isPlaying.value) return;
    _startSynth();
  }

  /// Soft tactile walking step cue for Virtual Yatra movement.
  void playSoftFootstep() {
    if (!sfxEnabled.value) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastStepMs < 140) return;
    _lastStepMs = now;
    footstepPlayCount += 1;
    _footstepWav ??= buildFootstepWav();
    final vol = (defaultSfxVolume * (volume.value / defaultAmbientVolume)).clamp(0.08, 0.34);
    unawaited(_safeCall(() async {
      final player = _ensureSfxPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(vol);
      await player.play(BytesSource(_footstepWav!, mimeType: 'audio/wav'));
    }));
  }

  /// Balanced, gentle temple bell cue capped below harsh loudness levels.
  void playTempleBell() {
    if (!sfxEnabled.value) return;
    bellPlayCount += 1;
    _bellWav ??= buildTempleBellWav();
    final vol = (defaultSfxVolume * 0.95).clamp(0.08, 0.32);
    unawaited(_safeCall(() async {
      final player = _ensureSfxPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(vol);
      await player.play(BytesSource(_bellWav!, mimeType: 'audio/wav'));
    }));
  }

  /// Warm ascending chime for completed role duty / Karma check-in.
  void playDutyChime() {
    if (!sfxEnabled.value) return;
    _chimeWav ??= buildDutyChimeWav();
    final vol = (defaultSfxVolume * 0.90).clamp(0.08, 0.30);
    unawaited(_safeCall(() async {
      final player = _ensureSfxPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(vol);
      await player.play(BytesSource(_chimeWav!, mimeType: 'audio/wav'));
    }));
  }

  Future<void> _safeCall(Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      debugPrint('[AmbientAudio] Platform audio skipped: $e');
    }
  }

  Uint8List _ambientWavForDeity(DeitySoundscape deity) {
    return _ambientCache.putIfAbsent(deity, () => buildAmbientLoopWav(deity));
  }

  /// Generates a seamless 4-second warm tanpura drone + soft breeze PCM WAV loop.
  static Uint8List buildAmbientLoopWav(DeitySoundscape deity) {
    const sampleRate = 22050;
    const seconds = 4;
    const totalSamples = sampleRate * seconds;
    final rootHz = switch (deity) {
      DeitySoundscape.shiva => 138.59, // C#3
      DeitySoundscape.vishnu => 130.81, // C3
      DeitySoundscape.devi => 146.83, // D3
      DeitySoundscape.generic => 130.81, // C3
    };
    final fifthHz = rootHz * 1.5;
    final octHz = rootHz * 2.0;

    final pcm = Int16List(totalSamples);
    double lpNoise = 0.0;
    int rng = 0x5A17D3;
    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      // Seamless cyclic slow breathing modulation (exact 1 cycle over 4 seconds)
      final lfo = 0.85 + 0.15 * math.sin(2.0 * math.pi * (i / totalSamples));
      final drone = 0.18 * math.sin(2.0 * math.pi * rootHz * t) +
          0.11 * math.sin(2.0 * math.pi * fifthHz * t) +
          0.07 * math.sin(2.0 * math.pi * octHz * t);
      // Gentle filtered temple-courtyard breeze / river shimmer
      rng = (rng * 1103515245 + 12345) & 0x7fffffff;
      final white = (rng / 0x3fffffff) - 1.0;
      lpNoise = lpNoise * 0.94 + white * 0.06;
      final sample = (drone * lfo + lpNoise * 0.18).clamp(-0.35, 0.35);
      pcm[i] = (sample * 32767.0).round();
    }
    return _encodeMono16Wav(pcm, sampleRate);
  }

  /// Generates a crisp, soft 140ms stone footstep PCM WAV.
  static Uint8List buildFootstepWav() {
    const sampleRate = 22050;
    const totalSamples = 3087; // ~0.14s
    final pcm = Int16List(totalSamples);
    int rng = 0x13579B;
    double lp = 0.0;
    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      final env = math.exp(-t * 36.0);
      final thud = 0.30 * math.sin(2.0 * math.pi * (145.0 - 40.0 * t) * t);
      rng = (rng * 1103515245 + 12345) & 0x7fffffff;
      final white = (rng / 0x3fffffff) - 1.0;
      lp = lp * 0.72 + white * 0.28;
      final sample = ((thud + lp * 0.24) * env).clamp(-0.38, 0.38);
      pcm[i] = (sample * 32767.0).round();
    }
    return _encodeMono16Wav(pcm, sampleRate);
  }

  /// Generates a warm, non-harsh 1.2s brass temple bell PCM WAV.
  static Uint8List buildTempleBellWav() {
    const sampleRate = 22050;
    const totalSamples = 26460; // 1.2s
    final pcm = Int16List(totalSamples);
    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      final attack = (t / 0.008).clamp(0.0, 1.0);
      final env = attack * math.exp(-t * 3.1);
      final s = 0.20 * math.sin(2.0 * math.pi * 528.0 * t) +
          0.11 * math.sin(2.0 * math.pi * 1056.0 * t) +
          0.06 * math.sin(2.0 * math.pi * 1584.0 * t);
      pcm[i] = ((s * env).clamp(-0.34, 0.34) * 32767.0).round();
    }
    return _encodeMono16Wav(pcm, sampleRate);
  }

  /// Generates a gentle two-note Karma completion chime PCM WAV.
  static Uint8List buildDutyChimeWav() {
    const sampleRate = 22050;
    const totalSamples = 13230; // 0.6s
    final pcm = Int16List(totalSamples);
    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      final n1 = t < 0.25 ? math.sin(2.0 * math.pi * 523.25 * t) * math.exp(-t * 8.0) : 0.0;
      final t2 = t - 0.16;
      final n2 = t2 >= 0.0 ? math.sin(2.0 * math.pi * 659.25 * t2) * math.exp(-t2 * 6.5) : 0.0;
      pcm[i] = (((n1 + n2) * 0.22).clamp(-0.32, 0.32) * 32767.0).round();
    }
    return _encodeMono16Wav(pcm, sampleRate);
  }

  static Uint8List _encodeMono16Wav(Int16List samples, int sampleRate) {
    final dataLen = samples.length * 2;
    final byteData = ByteData(44 + dataLen);
    void writeStr(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        byteData.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeStr(0, 'RIFF');
    byteData.setUint32(4, 36 + dataLen, Endian.little);
    writeStr(8, 'WAVE');
    writeStr(12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little); // PCM
    byteData.setUint16(22, 1, Endian.little); // mono
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    writeStr(36, 'data');
    byteData.setUint32(40, dataLen, Endian.little);
    for (int i = 0; i < samples.length; i++) {
      byteData.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  Map<String, double> getLayerLevels() {
    return {
      'drone': droneLevel.value,
      'chant': chantLevel.value,
      'nature': natureLevel.value,
    };
  }

  @override
  void onClose() {
    unawaited(_safeCall(() async {
      await _ambientPlayer?.dispose();
      await _sfxPlayer?.dispose();
    }));
    _ambientPlayer = null;
    _sfxPlayer = null;
    super.onClose();
  }
}
