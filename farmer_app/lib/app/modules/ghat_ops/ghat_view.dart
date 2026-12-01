import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/dharma_app_bar.dart';
import '../../core/widgets/dharma_card.dart';

class GhatView extends StatelessWidget {
  const GhatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DharmaAppBar(title: 'Ghat Operations'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SACRED RIVERFRONTS',
              style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
            ),
            const SizedBox(height: 24),
            _buildGhatCard(
              'Dashashwamedh Ghat',
              'Live: Ganga Aarti at 6:30 PM',
            ),
            _buildGhatCard(
              'Assi Ghat',
              'Morning Subah-e-Banaras at 5:00 AM',
            ),
            _buildGhatCard('Manikarnika Ghat', 'Eternal Flame'),
          ],
        ),
      ),
    );
  }

  Widget _buildGhatCard(String name, String status) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: DharmaCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  name,
                  style: AppTheme.headlineStyle.copyWith(fontSize: 22),
                ),
                const Spacer(),
                const Icon(
                  Icons.water_drop,
                  color: AppColors.governmentBlue,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.libertyGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  status,
                  style: AppTheme.goldLabelStyle.copyWith(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              icon: const Icon(Icons.map, size: 16),
              label: Text('Navigate to Ghat', style: AppTheme.labelStyle),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
