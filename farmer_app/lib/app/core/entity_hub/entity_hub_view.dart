import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/dharma_card.dart';
import '../widgets/dharma_button.dart';
import 'entity_hub_config.dart';
import 'entity_hub_controller.dart';
import '../../data/services/sacred_time_service.dart';

class EntityHubView extends GetView<EntityHubController> {
  final EntityHubConfig config;

  const EntityHubView({
    super.key,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator());
        }

        final data = controller.institutionData.value;
        final status = controller.sacredStatus.value;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(data?['name'] ?? config.title,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
                background: Container(
                  color: config.accentColor,
                  child: const Center(
                    child: Icon(Icons.temple_hindu, size: 80, color: Colors.white24),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuickActions(),
                    const SizedBox(height: 24),
                    _buildSacredStatus(status),
                    const SizedBox(height: 32),
                    ...config.sections.map((section) => _buildSection(section, data)),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Obx(() => Container(
        width: Get.width * 0.9,
        height: 56,
        child: DharmaButton(
          label: controller.isFollowing.value ? 'FOLLOWING' : 'FOLLOW INSTITUTION',
          onPressed: controller.toggleFollow,
          isPrimary: !controller.isFollowing.value,
        ),
      )),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _actionIcon(Icons.navigation, 'Navigate', AppColors.governmentBlue),
        _actionIcon(Icons.phone, 'Call', AppColors.libertyGreen),
        _actionIcon(Icons.share, 'Share', AppColors.templeGold),
        _actionIcon(Icons.chat_bubble, 'Sangha', AppColors.heritageBrown),
      ],
    );
  }

  Widget _actionIcon(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12)),
      ],
    );
  }

  Widget _buildSacredStatus(SacredTimeStatus? status) {
    if (status == null) return const SizedBox.shrink();
    return DharmaCard(
      color: _getStatusColor(status.state).withOpacity(0.1),
      child: Row(
        children: [
          Icon(Icons.brightness_high, color: _getStatusColor(status.state)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(status.label, style: AppTheme.headlineStyle.copyWith(fontSize: 18, color: _getStatusColor(status.state))),
                Text('Next: ${status.nextEvent} in 18 min', style: AppTheme.labelStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(SacredState state) {
    switch (state) {
      case SacredState.open: return AppColors.libertyGreen;
      case SacredState.arati: return AppColors.templeGold;
      default: return Colors.redAccent;
    }
  }

  Widget _buildSection(HubSection section, dynamic data) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(section.label.toUpperCase(), style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2)),
          const SizedBox(height: 12),
          _buildSectionContent(section, data),
        ],
      ),
    );
  }

  Widget _buildSectionContent(HubSection section, dynamic data) {
    switch (section.id) {
      case 'about':
        return Text(data?['description'] ?? 'No description available.', style: AppTheme.bodyStyle);
      case 'schedule':
        return Column(
          children: controller.schedule.map((s) => ListTile(
            leading: const Icon(Icons.schedule, size: 18),
            title: Text(s['event'] ?? ''),
            trailing: Text(s['time'] ?? ''),
            contentPadding: EdgeInsets.zero,
          )).toList(),
        );
      default:
        return Text('Content for ${section.label} coming soon.', style: AppTheme.labelStyle);
    }
  }
}
