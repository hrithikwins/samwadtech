import 'package:flutter/material.dart';

class SacredLivePlayer extends StatefulWidget {
  final String streamUrl;
  final String title;

  const SacredLivePlayer({
    super.key,
    required this.streamUrl,
    this.title = 'Live Stream',
  });

  @override
  State<SacredLivePlayer> createState() => _SacredLivePlayerState();
}

class _SacredLivePlayerState extends State<SacredLivePlayer> {
  bool _isBuffering = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isBuffering = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!_isBuffering)
            Image.asset(
              'assets/images/onboarding_sacred.webp',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          if (_isBuffering)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'LIVE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (!_isBuffering)
            const Icon(
              Icons.play_circle_fill,
              color: Colors.white,
              size: 50,
            ),
        ],
      ),
    );
  }
}
