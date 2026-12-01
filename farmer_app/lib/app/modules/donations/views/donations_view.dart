import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../controllers/donations_controller.dart';
import '../views/my_contributions_view.dart';

class DonationsView extends GetView<DonationsController> {
  const DonationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DharmaAppBar(
        title: 'donations'.tr,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: AppColors.heritageBrown),
            onPressed: () => Get.to(() => const MyContributionsView()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.fetchCampaigns,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImpactBanner(),
              const SizedBox(height: 32),
              _buildAnnadanamQuickSponsor(),
              const SizedBox(height: 32),
              _buildActiveImpactCampaigns(),
              const SizedBox(height: 32),
              _buildBrowseByCategory(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImpactBanner() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.governmentBlue, AppColors.charcoal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'CIVILIZATIONAL_IMPACT'.tr.toUpperCase(),
            style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2, fontSize: 10),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildImpactStat('45,000+', 'Meals Served', Colors.white),
              _buildImpactStat('1,200+', 'Students Supported', Colors.white),
              _buildImpactStat('12', 'Temples Restored', Colors.white),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Your Dakshina sustains the sacred ecology of Bharat.',
            textAlign: TextAlign.center,
            style: AppTheme.bodyStyle.copyWith(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildImpactStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: AppTheme.headlineStyle.copyWith(fontSize: 24, color: AppColors.templeGold)),
        const SizedBox(height: 4),
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 10, color: color.withOpacity(0.8))),
      ],
    );
  }

  Widget _buildAnnadanamQuickSponsor() {
    return DharmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant_rounded, color: Colors.orange, size: 28),
              const SizedBox(width: 12),
              Text('Annadanam Seva', style: AppTheme.headlineStyle.copyWith(fontSize: 20)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Directly impact lives through sanctified food distribution.', style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
          const SizedBox(height: 24),
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTypeChip('PERSON', 'One Person'),
              _buildTypeChip('FAMILY', 'A Family'),
              _buildTypeChip('EVENT', 'An Event'),
              _buildTypeChip('DAY', 'Full Day'),
            ],
          )),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    IconButton(onPressed: controller.decrementAnnadanam, icon: const Icon(Icons.remove)),
                    Obx(() => Text('${controller.annadanamQuantity.value}', style: AppTheme.headlineStyle.copyWith(fontSize: 18))),
                    IconButton(onPressed: controller.incrementAnnadanam, icon: const Icon(Icons.add)),
                  ],
                ),
              ),
              const Spacer(),
              DharmaButton(
                label: 'Sponsor Seva',
                onPressed: () => controller.donateAnnadanam('iskcon-mumbai'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String type, String label) {
    final isSelected = controller.annadanamType.value == type;
    return GestureDetector(
      onTap: () => controller.updateAnnadanamType(type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.templeGold : AppColors.warmWhite,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.heritageBrown,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildActiveImpactCampaigns() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sacred Missions', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
        const SizedBox(height: 16),
        Obx(() {
          if (controller.isLoading.value) {
            return const SkeletonFeed(itemCount: 2);
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.campaigns.length,
            separatorBuilder: (context, index) => const SizedBox(height: 20),
            itemBuilder: (context, index) {
              final campaign = controller.campaigns[index];
              final String? campaignImg = campaign.imageUrl;
              final bool hasCampaignImg = campaignImg != null && campaignImg.isNotEmpty && !campaignImg.contains('placeholder');
              return GestureDetector(
                onTap: () => controller.contribute(campaign.id),
                child: DharmaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Container(
                            height: 160,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              gradient: !hasCampaignImg
                                  ? const LinearGradient(
                                      colors: [AppColors.governmentBlue, Color(0xFF1B4332)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                              image: hasCampaignImg
                                  ? DecorationImage(
                                      image: NetworkImage(campaignImg),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: !hasCampaignImg
                                ? const Center(
                                    child: Icon(Icons.volunteer_activism_rounded, size: 48, color: AppColors.templeGold),
                                  )
                                : null,
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'IMPACT GOAL: ${campaign.targetAmount ~/ 100} LIVES',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(campaign.title, style: AppTheme.headlineStyle.copyWith(fontSize: 20)),
                            const SizedBox(height: 8),
                            Text(campaign.description, maxLines: 2, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: AppColors.charcoal.withOpacity(0.7))),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${(campaign.currentAmount / campaign.targetAmount * 100).toInt()}% OF IMPACT GOAL REACHED', style: AppTheme.goldLabelStyle.copyWith(fontSize: 10)),
                                      const SizedBox(height: 8),
                                      LinearProgressIndicator(
                                        value: campaign.currentAmount / campaign.targetAmount,
                                        backgroundColor: AppColors.warmWhite,
                                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.templeGold),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 24),
                                Column(
                                  children: [
                                    Text('${campaign.currentAmount ~/ 100}', style: AppTheme.headlineStyle.copyWith(fontSize: 18, color: AppColors.libertyGreen)),
                                    const Text('LIVES SAVED', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildBrowseByCategory() {
    final categories = [
      {'name': 'Annadanam', 'icon': Icons.restaurant_rounded, 'color': Colors.orange, 'impact': 'Hunger Alleviation'},
      {'name': 'Gau Seva', 'icon': Icons.pets_rounded, 'color': Colors.green, 'impact': 'Animal Welfare'},
      {'name': 'Education', 'icon': Icons.school_rounded, 'color': AppColors.governmentBlue, 'impact': 'Vidya Dana'},
      {'name': 'Temples', 'icon': Icons.fort_rounded, 'color': AppColors.templeGold, 'impact': 'Dharma Rakshana'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Impact Areas', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.0,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            final name = cat['name'] as String;
            return Obx(() {
              final isFollowing = controller.followedCauses.contains(name);
              final recognitions = controller.userRecognitions[name] ?? [];

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isFollowing ? AppColors.templeGold : AppColors.heritageBrownLight.withOpacity(0.1),
                    width: isFollowing ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(cat['icon'] as IconData, color: cat['color'] as Color, size: 24),
                    const SizedBox(height: 8),
                    Text(name, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(cat['impact'] as String, style: AppTheme.captionStyle.copyWith(fontSize: 8), textAlign: TextAlign.center),
                    if (recognitions.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.templeGold.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                        child: Text(recognitions.first.toUpperCase(), style: const TextStyle(fontSize: 8, color: AppColors.templeGold, fontWeight: FontWeight.bold)),
                      ),
                    ],
                    const Spacer(),
                    InkWell(
                      onTap: () => controller.toggleFollowCause(name),
                      child: Text(
                        isFollowing ? 'FOLLOWING' : '+ FOLLOW',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: isFollowing ? AppColors.templeGold : AppColors.heritageBrownLight,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            });
          },
        ),
      ],
    );
  }
}
