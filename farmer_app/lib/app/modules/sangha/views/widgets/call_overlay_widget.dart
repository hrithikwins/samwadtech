import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/theme/dharma_typography.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/services/realtime_communication_service.dart';

enum CallRole { caller, callee }

class CallOverlayWidget extends StatefulWidget {
  final String entityName;
  final String entityId;
  final bool isVideo;
  final String entityType;
  final CallRole role;
  final Function(int duration)? onCallEnd;

  const CallOverlayWidget({
    super.key,
    required this.entityName,
    required this.entityId,
    this.isVideo = false,
    this.entityType = 'user',
    this.role = CallRole.caller,
    this.onCallEnd,
  });

  @override
  State<CallOverlayWidget> createState() => _CallOverlayWidgetState();
}

class _CallOverlayWidgetState extends State<CallOverlayWidget>
    with TickerProviderStateMixin {

  final RealtimeCommunicationService _rtc = Get.find<RealtimeCommunicationService>();

  // Call state
  String _status = 'Calling...';
  int _durationSeconds = 0;
  Timer? _durationTimer;

  bool get _isConnected => _durationTimer != null;

  // Controls
  bool _isMuted = false;
  bool _isSpeaker = false;
  bool _isCameraOff = false;

  // Animations
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  StreamSubscription? _signalSub;
  bool _callEnded = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();

    // Listen for signaling events
    _signalSub = _rtc.callSignals.listen(_onSignalReceived);

    // Initiate call if caller
    if (widget.role == CallRole.caller) {
      _rtc.initiateCall(widget.entityId, isVideo: widget.isVideo);
    } else {
      // Callee: auto-send ringing
      _rtc.sendCallRinging(widget.entityId);
      setState(() => _status = 'Ringing...');
    }
  }

  void _onSignalReceived(Map<String, dynamic> signal) {
    final senderId = signal['sender_id'] as String?;
    if (senderId != widget.entityId) return;
    if (_callEnded) return;

    final event = signal['event'] as String? ?? signal[''] as String?;

    switch (event) {
      case 'ringing':
        if (mounted) setState(() => _status = 'Ringing...');
      case 'call_accept':
        if (mounted) {
          setState(() => _status = 'Connected');
          _pulseController.stop();
          _startCallTimer();
        }
      case 'call_decline':
        _endCallSession();
        if (mounted) {
          Get.snackbar('Call Declined', '$senderId declined the call',
              snackPosition: SnackPosition.BOTTOM);
          _closeCall();
        }
      case 'call_end':
        _endCallSession();
        if (mounted) {
          Get.snackbar('Call Ended', 'The other party ended the call',
              snackPosition: SnackPosition.BOTTOM);
          _closeCall();
        }
    }
  }

  void _startCallTimer() {
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _durationSeconds++);
    });
  }

  void _endCallSession() {
    _callEnded = true;
    _durationTimer?.cancel();
    _signalSub?.cancel();
    if (_isConnected) {
      _rtc.endCall(widget.entityId);
    }
  }

  void _closeCall() {
    _callEnded = true;
    _durationTimer?.cancel();
    _signalSub?.cancel();
    if (mounted) Get.back();
  }

  @override
  void dispose() {
    _endCallSession();
    _pulseController.dispose();
    _fadeController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _endCall() {
    widget.onCallEnd?.call(_durationSeconds);
    _endCallSession();
    _closeCall();
  }

  void _acceptCall() {
    _rtc.acceptCall(widget.entityId);
    setState(() => _status = 'Connected');
    _pulseController.stop();
    _startCallTimer();
  }

  void _declineCall() {
    _rtc.declineCall(widget.entityId);
    _endCallSession();
    _closeCall();
  }

  String _formatCallDuration() {
    final m = (_durationSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_durationSeconds % 60).toString().padLeft(2, '0');
    if (_durationSeconds >= 3600) {
      final h = (_durationSeconds ~/ 3600).toString().padLeft(2, '0');
      return '$h:$m:$s';
    }
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildBackground(),
            SafeArea(
              child: Column(
                children: [
                  _buildTopBar(),
                  const Spacer(flex: 1),
                  _buildProfileSection(),
                  const Spacer(flex: 2),
                  if (widget.role == CallRole.callee && !_isConnected)
                    _buildIncomingControls()
                  else if (_isConnected)
                    _buildConnectedControls()
                  else
                    _buildCallingControls(),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    if (widget.isVideo) {
      return Container(
        decoration: const BoxDecoration(color: AppColors.charcoal),
        child: Stack(
          children: [
            if (_isConnected)
              Center(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.videocam_off, color: Colors.white24, size: 64),
                        const SizedBox(height: 12),
                        Text('Video not available yet',
                            style: DharmaTypography.caption(color: Colors.white24, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
            if (_isConnected && !_isCameraOff)
              Positioned(
                right: 16,
                bottom: 200,
                child: Container(
                  width: 100, height: 140,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24, width: 1),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 12)],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Center(child: Icon(Icons.person, color: Colors.white30, size: 40)),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.governmentBlue, AppColors.darkestInkBlue, Colors.black],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white70, size: 30),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.isVideo ? Icons.videocam : Icons.phone,
                  size: 14, color: AppColors.templeGold,
                ),
                const SizedBox(width: 6),
                Text(
                  widget.isVideo ? 'Video Darshan' : 'Voice Darshan',
                  style: DharmaTypography.caption(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48), // Balance the back button
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Avatar pulse
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) => Container(
            width: 140 * (_isConnected ? 1.0 : _pulseAnimation.value),
            height: 140 * (_isConnected ? 1.0 : _pulseAnimation.value),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.governmentBlue.withOpacity(0.2),
              border: Border.all(color: AppColors.templeGold.withOpacity(0.4), width: 2),
              boxShadow: [BoxShadow(color: AppColors.governmentBlue.withOpacity(0.3), blurRadius: 30, spreadRadius: 2)],
            ),
            child: Icon(
              widget.entityType == 'temple' ? Icons.temple_hindu : Icons.person,
              size: 56, color: Colors.white70,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(widget.entityName, style: DharmaTypography.h1(
          color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: 0.5,
        )),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isConnected
              ? Text(_formatCallDuration(), key: ValueKey(_durationSeconds),
                  style: DharmaTypography.mono(color: AppColors.success, fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 2))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_status == 'Ringing...')
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SizedBox(
                          width: 14, height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white.withOpacity(0.6)),
                          ),
                        ),
                      ),
                    Text(_status, style: DharmaTypography.bodyStyle(color: Colors.white70, fontSize: 16)),
                  ],
                ),
        ),
        const SizedBox(height: 4),
        Text(widget.isVideo ? 'Video Call' : 'Voice Call',
            style: DharmaTypography.caption(color: Colors.white30, fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildIncomingControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(icon: Icons.call_end, label: 'Decline', isActive: false,
              color: const Color(0xFFE53935), onTap: _declineCall),
          _buildControlButton(icon: Icons.call, label: 'Accept', isActive: false,
              color: AppColors.success, onTap: _acceptCall),
        ],
      ),
    );
  }

  Widget _buildCallingControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(icon: Icons.volume_up, label: 'Speaker', isActive: _isSpeaker,
              onTap: () { setState(() => _isSpeaker = !_isSpeaker); HapticFeedback.lightImpact(); }),
          _buildEndCallButton(),
          _buildControlButton(icon: Icons.mic_off, label: 'Mute', isActive: _isMuted,
              onTap: () { setState(() => _isMuted = !_isMuted); HapticFeedback.lightImpact(); }),
        ],
      ),
    );
  }

  Widget _buildConnectedControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(icon: Icons.volume_up, label: 'Speaker', isActive: _isSpeaker,
                  onTap: () { setState(() => _isSpeaker = !_isSpeaker); HapticFeedback.lightImpact(); }),
              if (widget.isVideo)
                _buildControlButton(icon: _isCameraOff ? Icons.videocam_off : Icons.videocam, label: 'Camera', isActive: _isCameraOff,
                    onTap: () { setState(() => _isCameraOff = !_isCameraOff); HapticFeedback.lightImpact(); }),
              _buildControlButton(icon: _isMuted ? Icons.mic_off : Icons.mic, label: 'Mute', isActive: _isMuted,
                  onTap: () { setState(() => _isMuted = !_isMuted); HapticFeedback.lightImpact(); }),
            ],
          ),
          const SizedBox(height: 24),
          _buildEndCallButton(),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon, required String label, required bool isActive,
    Color? color, required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: color ?? (isActive ? Colors.white : Colors.white.withOpacity(0.12)),
              shape: BoxShape.circle,
              boxShadow: isActive
                  ? [BoxShadow(color: Colors.white.withOpacity(0.2), blurRadius: 12)]
                  : null,
            ),
            child: Icon(icon, color: isActive ? AppColors.charcoal : Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: DharmaTypography.caption(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildEndCallButton() {
    return GestureDetector(
      onTap: () { HapticFeedback.heavyImpact(); _endCall(); },
      child: Column(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFE53935),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: const Color(0xFFE53935).withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 4))],
            ),
            child: const Icon(Icons.call_end, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text('End', style: DharmaTypography.caption(color: const Color(0xFFE53935), fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
