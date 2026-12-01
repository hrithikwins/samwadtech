import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../controllers/farmer_tools_controller.dart';

class CropSynthesisView extends StatelessWidget {
  const CropSynthesisView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FarmerToolsController>();

    const crops = [
      {'id': 'wheat', 'name': 'गेहूं', 'icon': Icons.grass_rounded},
      {'id': 'soybean', 'name': 'सोयाबीन', 'icon': Icons.grain_rounded},
      {'id': 'chana', 'name': 'चना', 'icon': Icons.spa_rounded},
      {'id': 'garlic', 'name': 'लहसुन', 'icon': Icons.flare_rounded},
    ];

    return Obx(() {
      if (controller.isSynthesisLoading.value) {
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

      final res = controller.synthesisResult;
      final fert = (res['fertilizers'] as Map<String, dynamic>?) ?? {};
      final fin = (res['financials'] as Map<String, dynamic>?) ?? {};
      final schedule = (res['schedule'] as List<dynamic>?) ?? [];

      return RefreshIndicator(
        onRefresh: controller.runSynthesis,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppTokens.paddingHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Crop Selector Chips
              const Text(
                'संश्लेषण हेतु फसल चयन',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: crops.map((c) {
                    final isSelected = controller.synthesisCrop.value == c['id'];
                    return GestureDetector(
                      onTap: () => controller.setSynthesisCrop(c['id'] as String),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryTeal : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSelected ? AppColors.primaryTeal : AppColors.borderLight),
                        ),
                        child: Row(
                          children: [
                            Icon(c['icon'] as IconData, size: 16, color: isSelected ? Colors.white : AppColors.primaryTeal),
                            const SizedBox(width: 6),
                            Text(
                              c['name'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppTokens.gapCard),

              // Target Yield & Soil Parameters Card
              _buildSynthesisParametersCard(controller),
              const SizedBox(height: AppTokens.gapCard),

              // Synthesized Fertilizer Bag Output
              _buildSynthesizedBagsCard(fert, controller.plotAcres.value),
              const SizedBox(height: AppTokens.gapCard),

              // Split Application Schedule
              _buildApplicationSchedule(schedule),
              const SizedBox(height: AppTokens.gapCard),

              // Financial ROI Projection
              _buildFinancialRoiCard(fin),
              const SizedBox(height: 32),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSynthesisParametersCard(FarmerToolsController controller) {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'लक्ष्य पैदावार (प्रति एकड़)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${controller.targetYield.value.toInt()} क्विंटल/एकड़',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryTeal),
                ),
              ),
            ],
          ),
          Slider(
            value: controller.targetYield.value,
            min: 10,
            max: 35,
            divisions: 25,
            activeColor: AppColors.primaryTeal,
            inactiveColor: AppColors.borderLight,
            onChanged: (val) => controller.updateTargetYield(val),
          ),
          const SizedBox(height: 10),
          const Text(
            'मृदा उर्वरता स्तर',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildSoilStatusChip(controller, 'low', 'कम'),
              const SizedBox(width: 8),
              _buildSoilStatusChip(controller, 'medium', 'मध्यम'),
              const SizedBox(width: 8),
              _buildSoilStatusChip(controller, 'high', 'उच्च'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSoilStatusChip(FarmerToolsController controller, String status, String label) {
    final isSelected = controller.soilStatus.value == status;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.setSoilStatus(status),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryTeal : const Color(0xFFF7FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? AppColors.primaryTeal : AppColors.borderLight),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSynthesizedBagsCard(Map<String, dynamic> fert, double acres) {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'आवश्यक खाद गणना',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
              ),
              Text(
                'कुल $acres एकड़ हेतु',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTeal),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildFertilizerTile('यूरिया', '${fert['ureaBags'] ?? 7.6}', 'बोरी (50 किग्रा)', AppColors.primaryTeal),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFertilizerTile('डीएपी', '${fert['dapBags'] ?? 3.5}', 'बोरी (50 किग्रा)', AppColors.accentOchre),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFertilizerTile('पोटाश', '${fert['mopBags'] ?? 2.0}', 'बोरी (50 किग्रा)', AppColors.success),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildFertilizerTile('जिंक सल्फेट 21%', '${fert['zincSulphateKg'] ?? 38}', 'किलोग्राम (किग्रा)', const Color(0xFF3182CE)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFertilizerTile('सल्फर 90%', '${fert['sulphurBentoniteKg'] ?? 57}', 'किलोग्राम (किग्रा)', const Color(0xFF805AD5)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFertilizerTile(String title, String count, String unit, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(unit, style: const TextStyle(fontSize: 9, color: AppColors.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildApplicationSchedule(List<dynamic> schedule) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'खाद डालने की अवस्था एवं समय',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
        ),
        const SizedBox(height: 10),
        ...schedule.map((item) {
          final s = item as Map<String, dynamic>;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTokens.radiusItem),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        s['stage'] ?? '',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryTeal),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s['timing'] ?? '',
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'मात्रा: ${s['application'] ?? ''}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  s['instructions'] ?? '',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFinancialRoiCard(Map<String, dynamic> fin) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryTeal,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'संभावित आय व शुद्ध लाभ',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white70, letterSpacing: 0.8),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('अनुमानित लागत', style: TextStyle(fontSize: 11, color: Colors.white70), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('₹${fin['estimatedInputCostInr'] ?? 18450}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('अपेक्षित उपज', style: TextStyle(fontSize: 11, color: Colors.white70), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${fin['expectedYieldTotalQtl'] ?? 76} क्विंटल', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('संभावित लाभ', style: TextStyle(fontSize: 11, color: Colors.white70), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('₹${fin['projectedNetProfitInr'] ?? 198150}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF68D391)), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
