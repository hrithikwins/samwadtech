import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum RecordingCancelState { none, cancelling, locked }

class RecordingOverlayWidget extends StatelessWidget {
  final Duration duration;
  final Offset? fingerPosition;
  final RecordingCancelState cancelState;
  final double maxWidth;
  final bool isLocked;

  const RecordingOverlayWidget({
    super.key,
    required this.duration,
    this.fingerPosition,
    required this.cancelState,
    required this.maxWidth,
    this.isLocked = false,
  });

  String get _formattedDuration {
    final min = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$min:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final isCancelling = cancelState == RecordingCancelState.cancelling;
    final locked = isLocked || cancelState == RecordingCancelState.locked;

    return Container(
      width: maxWidth,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isCancelling
            ? Colors.red.shade50
            : (locked ? Colors.green.shade50 : AppColors.white),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isCancelling
                    ? Colors.red
                    : (locked ? Colors.green : Colors.black))
                .withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // Cancel zone indicator (left side)
              if (isCancelling)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 72,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red, size: 22),
                          SizedBox(height: 2),
                          Text(
                            'Cancel',
                            style: TextStyle(
                                color: Colors.red,
                                fontSize: 10,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Lock indicator
              if (locked)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock, color: Colors.green, size: 13),
                        SizedBox(width: 3),
                        Text(
                          'Locked',
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 10,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),

              // Main content
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Mic/Lock icon
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isCancelling
                          ? Colors.red.withOpacity(0.1)
                          : (locked
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1)),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      locked ? Icons.lock : Icons.mic,
                      color: isCancelling
                          ? Colors.red
                          : (locked ? Colors.green : Colors.red),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Timer
                  Text(
                    _formattedDuration,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: isCancelling ? Colors.red : Colors.black87,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),

                  // Hints
                  if (!isCancelling && !locked) ...[
                    const SizedBox(width: 12),
                    Text(
                      '◄ Slide to cancel',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_up,
                        color: Colors.grey.shade400, size: 18),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
