import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_card.dart';

class ARGuidedView extends StatelessWidget {
  final String templeName;
  const ARGuidedView({super.key, required this.templeName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Container(
            color: Colors.black,
            width: double.infinity,
            height: double.infinity,
            child: CustomPaint(painter: ARWorldPainter()),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'sacred_guide'.tr,
                      style: AppTheme.headlineStyle.copyWith(
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: DharmaCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'approaching'.trParams({'temple': templeName}),
                    style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'ar_guide_walk_hint'.tr,
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 100,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
              child: const Icon(Icons.explore, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class ARWorldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.templeGold.withOpacity(0.6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (double i = 0; i < size.width; i += 50) {
      canvas.drawLine(
        Offset(i, size.height),
        Offset(size.width / 2, size.height / 2),
        paint,
      );
    }

    final waypointPaint = Paint()..color = AppColors.templeGold;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2 - 40),
      10,
      waypointPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
