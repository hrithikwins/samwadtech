import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../data/repositories/order_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class OrderHistoryView extends StatelessWidget {
  const OrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = OrderRepository();
    final userId = Get.isRegistered<AuthController>() ? Get.find<AuthController>().currentUserId : '1';

    return Scaffold(
      appBar: DharmaAppBar(title: 'order_history'.tr),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: repository.getOrders(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('no_orders_found'.tr.toTitleCase(), style: DharmaTypography.body(color: AppColors.textSecondary)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: snapshot.data!.asMap().entries.map((entry) {
                final order = entry.value;
                return DharmaCard(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DharmaTypography.formatFolio('${'order'.tr.toUpperCase()} #${order['id']}'),
                            style: DharmaTypography.mono(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          _buildStatusChip(order['status']?.toString() ?? ''),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        (order['name']?.toString() ?? '').toTitleCase(),
                        style: DharmaTypography.h3(fontSize: 20, text: order['name']?.toString()),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${'placed_on'.tr} ${order['date']} ${DharmaTypography.middleDot} ₹${order['price']}',
                        style: DharmaTypography.caption(fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${'tracking_id'.tr}: ${order['trackingId']}',
                        style: DharmaTypography.mono(
                          color: AppColors.templeGold,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.libertyGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.toTitleCase(),
        style: DharmaTypography.small(
          color: AppColors.libertyGreen,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
