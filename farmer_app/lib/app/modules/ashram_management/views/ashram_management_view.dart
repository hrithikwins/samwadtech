import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_button.dart';
import '../controllers/ashram_management_controller.dart';

class AshramManagementView extends GetView<AshramManagementController> {
  const AshramManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DharmaAppBar(title: 'Ashram Management'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Room Inventory', style: AppTheme.headlineStyle.copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            Obx(
              () => Column(
                children: controller.roomInventory.map((room) {
                  return DharmaCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(room['type'], style: AppTheme.headlineStyle.copyWith(fontSize: 18)),
                            const SizedBox(height: 4),
                            Text('${room['available']} rooms available of ${room['total']}', style: AppTheme.labelStyle),
                          ],
                        ),
                        Text(
                          room['status'],
                          style: AppTheme.goldLabelStyle.copyWith(
                            color: room['available'] < 5 ? Colors.red : AppColors.templeGold,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 32),
            Text('Upcoming Retreats', style: AppTheme.headlineStyle.copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            Obx(
              () => Column(
                children: controller.upcomingRetreats.map((retreat) {
                  return DharmaCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(retreat['name'], style: AppTheme.headlineStyle.copyWith(fontSize: 18)),
                      subtitle: Text(retreat['date'], style: AppTheme.labelStyle),
                      trailing: Text(retreat['capacity'], style: AppTheme.dataStyle),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 40),
            DharmaButton(
              label: 'Add New Inventory',
              onPressed: () {},
              icon: Icons.add_business,
            ),
          ],
        ),
      ),
    );
  }
}
