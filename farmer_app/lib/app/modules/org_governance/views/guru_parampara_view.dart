import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';

class GuruParamparaView extends StatelessWidget {
  const GuruParamparaView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Guru Parampara'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  FadeInEntrance(
                    child: Text(
                      'UNBROKEN LINEAGE',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 4),
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 500,
                    width: double.infinity,
                    child: CustomPaint(painter: LineageTreePainter()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LineageTreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = AppColors.templeGold
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    final fillPaint =
        Paint()
          ..color = AppColors.warmWhite
          ..style = PaintingStyle.fill;

    // Draw tree structure
    _drawNode(canvas, Offset(size.width / 2, 50), 'Adi Guru', paint, fillPaint);

    canvas.drawLine(
      Offset(size.width / 2, 70),
      Offset(size.width / 2, 150),
      paint,
    );
    _drawNode(
      canvas,
      Offset(size.width / 2, 170),
      'Successor I',
      paint,
      fillPaint,
    );

    canvas.drawLine(
      Offset(size.width / 2, 190),
      Offset(size.width / 4, 270),
      paint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 190),
      Offset(size.width * 0.75, 270),
      paint,
    );

    _drawNode(
      canvas,
      Offset(size.width / 4, 290),
      'Branch A',
      paint,
      fillPaint,
    );
    _drawNode(
      canvas,
      Offset(size.width * 0.75, 290),
      'Branch B',
      paint,
      fillPaint,
    );
  }

  void _drawNode(Canvas canvas, Offset center, String label, Paint p, Paint f) {
    canvas.drawCircle(center, 25, f);
    canvas.drawCircle(center, 25, p);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
