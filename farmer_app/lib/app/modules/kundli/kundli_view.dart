import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';
import '../../core/widgets/fade_in_entrance.dart';
import '../../core/widgets/dharma_card.dart';
import 'kundli_controller.dart';

class KundliView extends StatelessWidget {
  const KundliView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(KundliController());

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: 'kundli_service'.tr),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  FadeInEntrance(child: _buildChart(controller)),
                  const SizedBox(height: 32),
                  _buildChartToggle(controller),
                  const SizedBox(height: 40),
                  FadeInEntrance(
                    delay: const Duration(milliseconds: 300),
                    child: _buildReportAction(controller),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(KundliController controller) {
    return DharmaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Obx(
            () => Text(
              '${controller.chartStyle.value} Indian Chart',
              style: AppTheme.goldLabelStyle,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 250,
            width: 250,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.heritageBrown, width: 2),
            ),
            child: CustomPaint(painter: KundliPainter()),
          ),
          const SizedBox(height: 20),
          Text(
            'Lagna: Scorpio • Rashi: Meena',
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildChartToggle(KundliController controller) {
    return Obx(
      () => CupertinoSlidingSegmentedControl<String>(
        groupValue: controller.chartStyle.value,
        children: const {
          'North': Text('North Style'),
          'South': Text('South Style'),
        },
        onValueChanged: (val) {
          if (val != null) controller.chartStyle.value = val;
        },
      ),
    );
  }

  Widget _buildReportAction(KundliController controller) {
    return Obx(
      () => DharmaCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'DEEP DIVE INTERPRETATION',
              style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
            ),
            const SizedBox(height: 16),
            Text(
              'Get a comprehensive 40-page PDF report analyzing your career, health, and relationship prospects.',
              style: AppTheme.bodyStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            controller.isLoading.value
                ? const CupertinoActivityIndicator()
                : CupertinoButton(
                  color: AppColors.governmentBlue,
                  onPressed: () => controller.generateReport(),
                  child: const Text(
                    'Generate Full Report',
                    style: TextStyle(color: AppColors.white),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class KundliPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = AppColors.heritageBrown
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;

    // Draw external box
    canvas.drawRect(Offset.zero & size, paint);

    // Draw North style diamonds
    canvas.drawLine(Offset(0, 0), Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(0, size.height / 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width, size.height / 2),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width / 2, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height / 2),
      Offset(size.width / 2, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
