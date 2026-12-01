import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../controllers/farmer_tools_controller.dart';

class FarmManagementView extends StatelessWidget {
  const FarmManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FarmerToolsController>();

    return Obx(() {
      if (controller.isManagementLoading.value) {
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

      final plot = controller.plotData;
      final fin = controller.financials;
      final soil = controller.soilHealth;

      return RefreshIndicator(
        onRefresh: controller.loadFarmManagement,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppTokens.paddingHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Active Plot Cadastral Card
              _buildPlotHeroCard(plot),
              const SizedBox(height: AppTokens.gapCard),

              // Financial Ledger Summary
              _buildFinancialSummaryCard(fin),
              const SizedBox(height: AppTokens.gapCard),

              // Soil Health & Nutrient Balance
              _buildSoilNutrientCard(soil),
              const SizedBox(height: AppTokens.gapCard),

              // Activity Operations Log with Add Button
              _buildActivitySection(context, controller),
              const SizedBox(height: 32),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildPlotHeroCard(Map<String, dynamic> plot) {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTeal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.terrain_rounded, color: AppColors.primaryTeal, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plot['plotName'] ?? 'खसरा 142/2',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'क्षेत्रफल: ${plot['areaAcres'] ?? '3.8'} एकड़',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('भूलेख सत्यापित', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.success)),
              ),
            ],
          ),
          const Divider(height: 24, thickness: 0.8),
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.grass_rounded,
                  label: 'सक्रिय फसल',
                  value: plot['activeCrop'] ?? 'शरबती गेहूं सी-306',
                ),
              ),
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.water_drop_rounded,
                  label: 'सिंचाई साधन',
                  value: plot['irrigationSource'] ?? 'नलकूप + नहर ड्रिप',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialSummaryCard(Map<String, dynamic> fin) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryTeal,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTeal.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'खेत वित्तीय बहीखाता',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white70, letterSpacing: 0.8),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('कुल दर्ज व्यय', style: TextStyle(fontSize: 11, color: Colors.white70)),
                  const SizedBox(height: 2),
                  Text(
                    '₹${fin['totalExpensesInr'] ?? 8950}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ],
              ),
              Container(width: 1, height: 36, color: Colors.white24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('अनुमानित शुद्ध आय', style: TextStyle(fontSize: 11, color: Colors.white70)),
                  const SizedBox(height: 2),
                  Text(
                    '₹${fin['projectedNetProfitInr'] ?? 115850}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF68D391)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSoilNutrientCard(Map<String, dynamic> soil) {
    return DharmaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'मृदा पोषक तत्व स्थिति',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
              ),
              Text(
                'pH: ${soil['phLevel'] ?? 7.4}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryTeal),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildNutrientGauge('नाइट्रोजन (N)', '${soil['availableNitrogenKgHa'] ?? 210} किग्रा/हे', 'मध्यम स्तर', AppColors.accentOchre),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildNutrientGauge('फॉस्फोरस (P)', '${soil['availablePhosphorusKgHa'] ?? 18.5} किग्रा/हे', 'संतोषजनक स्तर', AppColors.primaryTeal),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildNutrientGauge('पोटाश (K)', '${soil['availablePotassiumKgHa'] ?? 340} किग्रा/हे', 'उत्तम स्तर', AppColors.success),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientGauge(String name, String value, String rating, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(rating, style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildActivitySection(BuildContext context, FarmerToolsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'खेत गतिविधियां',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8),
            ),
            GestureDetector(
              onTap: () => _showAddActivityDialog(context, controller),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text('कार्य जोड़ें', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...controller.activities.map((act) {
          final isCompleted = act['status'] == 'completed';
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTokens.radiusItem),
              border: Border.all(color: isCompleted ? AppColors.success.withValues(alpha: 0.3) : AppColors.borderLight),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCompleted ? Icons.check_circle_rounded : Icons.schedule_rounded,
                  color: isCompleted ? AppColors.success : AppColors.accentOchre,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              act['title'] ?? '',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            ),
                          ),
                          Text(
                            act['date'] ?? '',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                      if (act['notes'] != null && (act['notes'] as String).isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          act['notes'],
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'लागत: ₹${act['costInr'] ?? 0}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTeal),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _showAddActivityDialog(BuildContext context, FarmerToolsController controller) {
    final titleCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String selectedType = 'irrigation';

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'नई खेत गतिविधि दर्ज करें',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'कार्य का विवरण (उदा. दूसरा यूरिया छिड़काव)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: costCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'लागत (रुपये में)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'अतिरिक्त विवरण या टिप्पणी',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DharmaButton(
                label: 'गतिविधि सुरक्षित करें',
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty) {
                    controller.addActivity(
                      title: titleCtrl.text,
                      activityType: selectedType,
                      costInr: double.tryParse(costCtrl.text) ?? 0,
                      notes: notesCtrl.text,
                    );
                    Get.back();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat({required IconData icon, required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.primaryTeal),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ],
    );
  }
}
