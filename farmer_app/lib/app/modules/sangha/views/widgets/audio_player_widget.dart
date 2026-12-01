import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/theme/dharma_typography.dart';
import '../../../../core/theme/app_colors.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String audioUrl;
  final bool isLocal;

  const AudioPlayerWidget({
    super.key,
    required this.audioUrl,
    this.isLocal = false,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  AudioPlayer? _player;
  PlayerState _playerState = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription? _positionSub;
  StreamSubscription? _stateSub;
  StreamSubscription? _durationSub;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  void _initPlayer() {
    _player = AudioPlayer();
    _positionSub = _player!.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _stateSub = _player!.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playerState = s);
    });
    _durationSub = _player!.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
  }

  double _playbackSpeed = 1.0;

  void _cycleSpeed() {
    setState(() {
      if (_playbackSpeed == 1.0) {
        _playbackSpeed = 1.5;
      } else if (_playbackSpeed == 1.5) {
        _playbackSpeed = 2.0;
      } else {
        _playbackSpeed = 1.0;
      }
    });
    _player?.setPlaybackRate(_playbackSpeed);
  }

  Future<void> _play() async {
    if (_playerState == PlayerState.playing) {
      await _player!.pause();
    } else if (_playerState == PlayerState.paused) {
      await _player!.resume();
    } else {
      final source = widget.isLocal
          ? DeviceFileSource(widget.audioUrl)
          : UrlSource(widget.audioUrl);
      await _player!.play(source);
      if (_playbackSpeed != 1.0) {
        await _player!.setPlaybackRate(_playbackSpeed);
      }
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _stateSub?.cancel();
    _durationSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get _progress {
    if (_duration.inMilliseconds == 0) return 0;
    return (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = _playerState == PlayerState.playing;
    final hasDuration = _duration.inMilliseconds > 0;
    final progress = _progress;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _play,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.governmentBlue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPlaying ? Icons.pause : Icons.play_arrow,
              color: AppColors.governmentBlue,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: hasDuration ? progress : 0.3,
                  backgroundColor: AppColors.border.withOpacity(0.3),
                  valueColor:
                      AlwaysStoppedAnimation(AppColors.governmentBlue),
                  minHeight: 3,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    hasDuration ? _fmt(_position) : _fmt(Duration.zero),
                    style: DharmaTypography.caption(fontSize: 10, color: Colors.black54),
                  ),
                  Text(
                    hasDuration ? _fmt(_duration) : '',
                    style: DharmaTypography.caption(fontSize: 10, color: Colors.black38),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _cycleSpeed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _playbackSpeed != 1.0
                  ? AppColors.templeGold.withValues(alpha: 0.2)
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _playbackSpeed != 1.0
                    ? AppColors.templeGold
                    : AppColors.border.withValues(alpha: 0.6),
                width: 1,
              ),
            ),
            child: Text(
              '${_playbackSpeed}x',
              style: DharmaTypography.mono(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _playbackSpeed != 1.0
                    ? AppColors.templeGold
                    : AppColors.governmentBlue,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
