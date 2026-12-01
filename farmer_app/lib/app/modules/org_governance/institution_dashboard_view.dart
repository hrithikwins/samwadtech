import 'package:flutter/cupertino.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';
import '../../core/widgets/dharma_card.dart';

class InstitutionDashboardView extends StatelessWidget {
  const InstitutionDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CinematicSliverAppBar(title: 'Institutional Dashboard'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildManagementTile(
                    'Team & Staff',
                    CupertinoIcons.person_2_square_stack,
                  ),
                  _buildManagementTile('Volunteer Pool', CupertinoIcons.group),
                  _buildManagementTile(
                    'Release Broadcast',
                    CupertinoIcons.speaker_2,
                  ),
                  _buildManagementTile(
                    'Facility Inventory',
                    CupertinoIcons.house_alt,
                  ),
                  const SizedBox(height: 40),
                  CupertinoButton(
                    color: AppColors.governmentBlue,
                    onPressed: () {},
                    child: const Text(
                      'Institutional Analytics',
                      style: TextStyle(color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementTile(String title, IconData icon) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.governmentBlue),
          const SizedBox(width: 20),
          Expanded(child: Text(title, style: AppTheme.bodyStyle)),
          const Icon(
            CupertinoIcons.chevron_right,
            size: 16,
            color: AppColors.heritageBrownLight,
          ),
        ],
      ),
    );
  }
}
