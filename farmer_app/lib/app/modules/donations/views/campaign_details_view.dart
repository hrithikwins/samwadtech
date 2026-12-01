import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dharma_app_bar.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_button.dart';
import '../controllers/campaign_details_controller.dart';

class CampaignDetailsView extends GetView<CampaignDetailsController> {
  const CampaignDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DharmaAppBar(title: 'Mission Details'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = controller.campaignData.value;
        if (data == null) return const Center(child: Text('Campaign not found'));
        final campaign = data['campaign'];

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHero(campaign),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOrganizationInfo(campaign),
                    const SizedBox(height: 24),
                    Text(campaign.title, style: AppTheme.headlineStyle.copyWith(fontSize: 28)),
                    const SizedBox(height: 32),
                    _buildOutcomeSummary(campaign, data['progress']),
                    const SizedBox(height: 32),
                    _buildStorySection(campaign),
                    const SizedBox(height: 32),
                    _buildBeneficiarySection(),
                    const SizedBox(height: 32),
                    _buildImpactMetrics(data['impact']),
                    const SizedBox(height: 32),
                    _buildImpactUpdates(data['reports']),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
      bottomNavigationBar: _buildBottomAction(),
    );
  }

  Widget _buildHero(dynamic campaign) {
    final String? img = campaign.imageUrl as String?;
    final bool hasValidImg = img != null && img.isNotEmpty && !img.contains('placeholder');
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: hasValidImg
          ? Image.network(
              img,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildHeroPlaceholder(),
            )
          : _buildHeroPlaceholder(),
    );
  }

  Widget _buildHeroPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.governmentBlue, Color(0xFF1B4332)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.volunteer_activism_rounded, size: 64, color: AppColors.templeGold),
      ),
    );
  }

  Widget _buildOrganizationInfo(dynamic campaign) {
    return Row(
      children: [
        const Icon(Icons.verified_user_rounded, color: AppColors.libertyGreen, size: 16),
        const SizedBox(width: 8),
        Text(
          'VERIFIED DHARMIC INSTITUTION',
          style: AppTheme.labelStyle.copyWith(fontSize: 10, color: AppColors.libertyGreen, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildOutcomeSummary(dynamic campaign, dynamic progress) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildOutcomeStat('${campaign.currentAmount ~/ 100}', 'LIVES IMPACTED'),
              const Spacer(),
              _buildOutcomeStat('${(campaign.targetAmount - campaign.currentAmount) ~/ 100}', 'LIVES AWAITING SUPPORT'),
            ],
          ),
          const SizedBox(height: 24),
          LinearProgressIndicator(
            value: (progress?.percentage ?? 0) / 100,
            minHeight: 12,
            backgroundColor: Colors.white,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.libertyGreen),
          ),
          const SizedBox(height: 12),
          Text(
            '${progress?.percentage.toInt() ?? 0}% of mission impact goal reached',
            style: AppTheme.captionStyle.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildOutcomeStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppTheme.headlineStyle.copyWith(fontSize: 32, color: AppColors.governmentBlue)),
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 10, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildStorySection(dynamic campaign) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Why This Exists', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
        const SizedBox(height: 12),
        Text(
          campaign.description,
          style: AppTheme.bodyStyle.copyWith(height: 1.6),
        ),
        const SizedBox(height: 16),
        Text(
          'Our mission is to sustain the sacred ecology of this region by providing foundational support to those who keep our traditions alive.',
          style: AppTheme.bodyStyle.copyWith(height: 1.6, fontStyle: FontStyle.italic, color: AppColors.charcoal.withOpacity(0.7)),
        ),
      ],
    );
  }

  Widget _buildBeneficiarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Who Benefits', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildBeneficiaryIcon(Icons.person_pin_rounded, 'Pilgrims'),
            _buildBeneficiaryIcon(Icons.school_rounded, 'Students'),
            _buildBeneficiaryIcon(Icons.home_work_rounded, 'Local Community'),
          ],
        ),
      ],
    );
  }

  Widget _buildBeneficiaryIcon(IconData icon, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.heritageBrown, size: 32),
          const SizedBox(height: 8),
          Text(label, style: AppTheme.captionStyle.copyWith(fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildImpactMetrics(List<dynamic> impact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Measurable Outcomes', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 2.5,
          ),
          itemCount: impact.isEmpty ? 2 : impact.length,
          itemBuilder: (context, index) {
            final metric = impact.isNotEmpty ? impact[index] : null;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.warmWhite),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.analytics_outlined, color: AppColors.templeGold),
                  const SizedBox(width: 12),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(metric?.metricValue.toInt().toString() ?? '100+', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold)),
                      Text(metric?.metricName ?? 'Meals Served', style: AppTheme.captionStyle.copyWith(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildImpactUpdates(List<dynamic> reports) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Impact Evidence', style: AppTheme.headlineStyle.copyWith(fontSize: 22)),
        const SizedBox(height: 16),
        if (reports.isEmpty)
          Text('Evidence of impact will be posted here as the mission progresses.', style: AppTheme.bodyStyle.copyWith(fontStyle: FontStyle.italic)),
        ...reports.map((r) => DharmaCard(
          margin: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.title, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(r.content, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.image_outlined, size: 16, color: AppColors.heritageBrownLight),
                  SizedBox(width: 8),
                  Text('3 Photos Attached', style: TextStyle(fontSize: 12, color: AppColors.heritageBrownLight)),
                ],
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.warmWhite)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Direct Trust Contribution', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.bold)),
                Text('Opens official temple trust website.', style: AppTheme.captionStyle),
              ],
            ),
          ),
          const SizedBox(width: 16),
          DharmaButton(
            label: 'Donate on Trust Site',
            onPressed: () => controller.initiateDonation(),
          ),
        ],
      ),
    );
  }
}
