import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/repositories/trust_management_repository.dart';

class AdminConsoleView extends StatelessWidget {
  const AdminConsoleView({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = TrustManagementRepository();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Trust Console'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'B2B ASSET MANAGEMENT',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Institutional Assets'),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: repository.getManagedAssets('trust-001'),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CupertinoActivityIndicator());
                      }
                      final assets = snapshot.data ?? [];
                      return Column(
                        children:
                            assets.map((a) => _buildAssetCard(a)).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                  _buildSectionTitle('Staff & Role Management'),
                  _buildStaffAction('Assign New Pandit', CupertinoIcons.person_add),
                  _buildStaffAction('Audit Financial Logs', CupertinoIcons.doc_text_search),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(title, style: AppTheme.headlineStyle.copyWith(fontSize: 20)),
    );
  }

  Widget _buildAssetCard(Map<String, dynamic> asset) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(asset['temple'], style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
              Text(asset['type'], style: AppTheme.dataStyle),
            ],
          ),
          const Spacer(),
          Text('₹${asset['value']}', style: AppTheme.goldLabelStyle),
        ],
      ),
    );
  }

  Widget _buildStaffAction(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.governmentBlue),
          const SizedBox(width: 16),
          Text(title, style: AppTheme.labelStyle),
          const Spacer(),
          const Icon(CupertinoIcons.chevron_right, size: 14),
        ],
      ),
    );
  }
}
