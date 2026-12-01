import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../controllers/farmer_tools_controller.dart';

class CropMonitoringView extends StatelessWidget {
  const CropMonitoringView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FarmerToolsController>();

    const symptomsList = [
      {'id': 'yellow_leaves', 'label': 'पत्तियां पीली पड़ना'},
      {'id': 'yellow_stripes', 'label': 'पीली धारियां'},
      {'id': 'powder_on_leaves', 'label': 'फफूंद या सफेद पाउडर'},
      {'id': 'stunted_growth', 'label': 'बढ़वार रुकना'},
      {'id': 'drying_plants', 'label': 'पौधों का सूखना'},
      {'id': 'curled_leaf_tips', 'label': 'पत्तियां मुड़ना'},
    ];

    return Obx(() {
      if (controller.isMonitoringLoading.value) {
        return const SingleChildScrollView(
          padding: EdgeInsets.all(AppTokens.paddingHorizontal),
          child: Column(
            children: [
              SkeletonCard(),
              SkeletonCard(),
            ],
          ),
        );
      }

      final tel = controller.monitoringTelemetry;

      return RefreshIndicator(
        onRefresh: controller.loadCropMonitoring,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppTokens.paddingHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Canopy Health & Growth Telemetry
              _buildCanopyTelemetryHero(tel),
              const SizedBox(height: AppTokens.gapCard),

              // Interactive Symptom Diagnostic Filter
              const Text(
                'लक्षण पहचान व रोग निदान',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
              ),
              const SizedBox(height: 4),
              const Text(
                'खेत में दिखाई दे रहे लक्षणों पर टैप करें:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: symptomsList.map((sym) {
                  final isSelected = controller.selectedSymptoms.contains(sym['id']);
                  return FilterChip(
                    label: Text(
                      sym['label']!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) => controller.toggleSymptom(sym['id']!),
                    backgroundColor: Colors.white,
                    selectedColor: AppColors.primaryTeal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: isSelected ? AppColors.primaryTeal : AppColors.borderLight),
                    ),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
              const SizedBox(height: AppTokens.gapCard),

              // ICAR Diagnoses & Remedies
              const Text(
                'वैज्ञानिक समाधान एवं उपचार',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
              ),
              const SizedBox(height: 10),
              ...controller.diagnoses.map((diag) => _buildDiagnosisCard(diag)),
              const SizedBox(height: 32),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCanopyTelemetryHero(Map<String, dynamic> tel) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tel['crop'] ?? 'शरबती गेहूं सी-306',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  Text(
                    'अवस्था: ${tel['growthStage'] ?? 'ताज जड़ अवस्था (CRI)'}',
                    style: const TextStyle(fontSize: 12, color: AppColors.primaryTeal, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'NDVI ${tel['canopyVegetationIndexNdvi'] ?? '0.72'}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.success),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (tel['stageProgressPct'] as num?)?.toDouble() != null
                  ? (tel['stageProgressPct'] as num).toDouble() / 100.0
                  : 0.35,
              backgroundColor: AppColors.borderLight,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('बुवाई के दिन: ${tel['daysAfterSowing'] ?? 28} दिन', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              Text('प्रगति: ${tel['stageProgressPct'] ?? 35}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryTeal)),
            ],
          ),
          const Divider(height: 24, thickness: 0.8),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'कैनोपी स्वास्थ्य',
                  tel['canopyStatus'] ?? 'उत्कृष्ट विकास',
                  Icons.eco_rounded,
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricItem(
                  'मृदा नमी स्थिति',
                  'पर्याप्त नमी (68%)',
                  Icons.water_drop_rounded,
                  AppColors.primaryTeal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _buildDiagnosisCard(Map<String, dynamic> diag) {
    final isSevere = diag['severity'] == 'severe';
    final rawName = (diag['diseaseNameHi'] ?? '') as String;
    final cleanName = rawName.contains(' / ') ? rawName.split(' / ').first : rawName.replaceAll('/', ' - ');

    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  cleanName,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isSevere ? AppColors.error.withValues(alpha: 0.12) : AppColors.accentOchre.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isSevere ? 'गंभीर स्थिति' : 'मध्यम स्तर',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isSevere ? AppColors.error : AppColors.accentOchre,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF2F7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.science_rounded, size: 14, color: AppColors.primaryTeal),
                    SizedBox(width: 4),
                    Text(
                      'रासायनिक उपचार:',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTeal),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  diag['chemicalRemedy'] ?? '',
                  style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.eco_rounded, size: 14, color: AppColors.success),
                    SizedBox(width: 4),
                    Text(
                      'जैविक व प्राकृतिक उपचार:',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.success),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  diag['organicRemedy'] ?? '',
                  style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'स्त्रोत: ${diag['icarProtocolRef'] ?? 'भारतीय कृषि अनुसंधान परिषद (ICAR) दिशा-निर्देश'}',
            style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
