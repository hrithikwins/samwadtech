import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';

class InstitutionDetailView extends StatelessWidget {
  final Map<String, dynamic> org;
  const InstitutionDetailView({super.key, required this.org});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: org['name']),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHistoryCard(),
                  const SizedBox(height: 40),
                  _buildLineageSection(),
                  const SizedBox(height: 40),
                  _buildPublications(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard() {
    return DharmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TRADITIONAL ROOTS', style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2)),
          const SizedBox(height: 16),
          Text(org['history'] ?? 'Established centuries ago, preserving sacred knowledge.', style: AppTheme.bodyStyle),
        ],
      ),
    );
  }

  Widget _buildLineageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('GURU PARAMPARA', style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2)),
        const SizedBox(height: 24),
        SizedBox(
          height: 200,
          width: double.infinity,
          child: CustomPaint(painter: LineagePainter()),
        ),
      ],
    );
  }

  Widget _buildPublications() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DIGITAL PUBLICATIONS', style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2)),
        const SizedBox(height: 16),
        _buildDocRow('Vedic Annual Report 2024'),
        _buildDocRow('Sampradaya Guidelines'),
      ],
    );
  }

  Widget _buildDocRow(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.warmWhite),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(CupertinoIcons.doc_text, color: AppColors.heritageBrown),
          const SizedBox(width: 16),
          Text(title, style: AppTheme.labelStyle),
          const Spacer(),
          const Icon(CupertinoIcons.cloud_download, size: 16),
        ],
      ),
    );
  }
}

class LineagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.templeGold
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = AppColors.warmWhite
      ..style = PaintingStyle.fill;

    // Simplified Lineage Tree Drawing
    canvas.drawCircle(Offset(size.width / 2, 30), 20, nodePaint);
    canvas.drawCircle(Offset(size.width / 2, 30), 20, paint);

    canvas.drawLine(Offset(size.width / 2, 50), Offset(size.width / 2, 100), paint);

    canvas.drawCircle(Offset(size.width / 2, 120), 20, nodePaint);
    canvas.drawCircle(Offset(size.width / 2, 120), 20, paint);

    canvas.drawLine(Offset(size.width / 2, 140), Offset(size.width / 4, 180), paint);
    canvas.drawLine(Offset(size.width / 2, 140), Offset(size.width * 0.75, 180), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
