import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/cinematic_app_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/domain/volunteering/entities/volunteer_opportunity.dart';
import '../controllers/volunteer_pool_controller.dart';

class VolunteerOpportunitiesView extends GetView<VolunteerPoolController> {
  const VolunteerOpportunitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Seva Opportunities'),
          SliverToBoxAdapter(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CupertinoActivityIndicator());
              }
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCategoryFilter(),
                    const SizedBox(height: 24),
                    _buildOpportunitiesList(),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    final categories = [
      'All',
      'Temple Service',
      'Annadanam',
      'Events',
      'Teaching',
      'Digital Contribution',
      'Translation',
      'Pilgrimage Support',
      'Administration'
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: index == 0 ? AppColors.governmentBlue : AppColors.warmWhite,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              categories[index],
              style: TextStyle(
                color: index == 0 ? AppColors.white : AppColors.heritageBrown,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOpportunitiesList() {
    if (controller.availableOpportunities.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text('No active opportunities found.'),
        ),
      );
    }
    return Column(
      children: controller.availableOpportunities.map((opp) {
        return DharmaCard(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.templeGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      opp.category.toUpperCase(),
                      style: AppTheme.goldLabelStyle.copyWith(fontSize: 10, letterSpacing: 1),
                    ),
                  ),
                  Text(
                    opp.isDigital ? 'DIGITAL' : opp.location,
                    style: AppTheme.labelStyle.copyWith(fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(opp.title, style: AppTheme.headlineStyle.copyWith(fontSize: 20)),
              const SizedBox(height: 8),
              Text(opp.description, style: AppTheme.bodyStyle, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SKILLS REQUIRED'),
                        Text(opp.requiredSkills.isEmpty ? 'None' : opp.requiredSkills.join(', '), style: AppTheme.bodyStyle.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        color: AppColors.governmentBlue,
                        onPressed: () => _showJoinConfirmation(opp),
                        child: const Text('Join Seva', style: TextStyle(fontSize: 14)),
                      ),
                      const SizedBox(height: 8),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => _showLogHoursDialog(opp),
                        child: const Text('Log Hours', style: TextStyle(fontSize: 12, color: AppColors.governmentBlue)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _showLogHoursDialog(VolunteerOpportunity opp) {
    final TextEditingController hoursController = TextEditingController();
    Get.dialog(
      CupertinoAlertDialog(
        title: Text('Log Seva Hours'),
        content: Column(
          children: [
            const Text('Enter hours served for:'),
            Text(opp.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            CupertinoTextField(
              controller: hoursController,
              placeholder: 'Hours (e.g. 2.5)',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Get.back(),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Log'),
            onPressed: () {
              final hours = double.tryParse(hoursController.text);
              if (hours != null) {
                controller.logHours(opp.id, hours);
              }
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showJoinConfirmation(VolunteerOpportunity opp) {
    Get.dialog(
      CupertinoAlertDialog(
        title: Text('Join Seva: ${opp.title}'),
        content: const Text('Would you like to participate in this opportunity? This will be added to your seva journey.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Get.back(),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Confirm'),
            onPressed: () {
              controller.joinOpportunity(opp.id);
              Get.back();
            },
          ),
        ],
      ),
    );
  }
}
