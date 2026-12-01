import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_button.dart';
import '../controllers/trust_management_controller.dart';

class TrustDashboardView extends GetView<TrustManagementController> {
  const TrustDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DharmaAppBar(title: 'Trust Dashboard'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTrustHeader(),
            const SizedBox(height: 32),
            Text('Transparency Reports', style: AppTheme.headlineStyle.copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            Obx(
              () => Column(
                children: controller.transparencyReports.map((report) {
                  return DharmaCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.description, color: AppColors.governmentBlue),
                      title: Text(report['title'], style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                      subtitle: Text(report['date'], style: AppTheme.labelStyle),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.libertyGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          report['status'],
                          style: AppTheme.dataStyle.copyWith(color: AppColors.libertyGreen),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 32),
            Text('Board of Trustees', style: AppTheme.headlineStyle.copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            Obx(
              () => Column(
                children: controller.trustees.map((trustee) {
                  return DharmaCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppColors.warmWhite,
                          child: Icon(Icons.person, color: AppColors.heritageBrown),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(trustee['name'], style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                            Text(trustee['role'], style: AppTheme.labelStyle),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 40),
            DharmaButton(
              label: 'Institutional Analytics',
              onPressed: () {},
              icon: Icons.analytics,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrustHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.governmentBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Text(controller.trustName.value, style: AppTheme.headlineStyle.copyWith(color: AppColors.white, fontSize: 24))),
          const SizedBox(height: 8),
          Obx(() => Text(controller.trustType.value, style: AppTheme.labelStyle.copyWith(color: AppColors.white.withOpacity(0.7)))),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMetric('Donors', '12.5k'),
              const SizedBox(width: 24),
              _buildMetric('Impact Score', '98%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppTheme.headlineStyle.copyWith(color: AppColors.templeGold, fontSize: 20)),
        Text(label, style: AppTheme.labelStyle.copyWith(color: AppColors.white.withOpacity(0.5), fontSize: 12)),
      ],
    );
  }
}
