import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';

class ArchiveDetailView extends StatelessWidget {
  final Map<String, dynamic> item;
  const ArchiveDetailView({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'Manuscript Review'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: DharmaCard(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Text(
                            'ORIGINAL SCRIPT',
                            style: AppTheme.goldLabelStyle.copyWith(
                              letterSpacing: 4,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 300,
                            width: double.infinity,
                            child: CustomPaint(painter: ManuscriptPainter()),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'TRANSCRIPT & ANALYSIS',
                    style: AppTheme.headlineStyle.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 16),
                  Text(item['transcript'], style: AppTheme.bodyStyle),
                  const SizedBox(height: 40),
                  CupertinoButton(
                    color: AppColors.governmentBlue,
                    onPressed:
                        () => Get.snackbar(
                          'Download',
                          'High-fidelity PDF download initiated.',
                        ),
                    child: const Text(
                      'Download HD Scan',
                      style: TextStyle(color: AppColors.white),
                    ),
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

class ManuscriptPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = AppColors.heritageBrown.withOpacity(0.3)
          ..strokeWidth = 1;

    for (double i = 40; i < size.height; i += 30) {
      canvas.drawLine(Offset(20, i), Offset(size.width - 20, i), paint);
    }

    final textPaint =
        Paint()
          ..color = AppColors.charcoal.withOpacity(0.6)
          ..strokeWidth = 2;

    for (double i = 40; i < size.height - 40; i += 30) {
      canvas.drawCircle(Offset(40, i - 10), 3, textPaint);
      canvas.drawLine(Offset(50, i - 10), Offset(100, i - 10), textPaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
