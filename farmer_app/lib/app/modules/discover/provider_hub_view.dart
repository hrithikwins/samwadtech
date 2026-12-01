import 'package:flutter/cupertino.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cinematic_app_bar.dart';
import '../../core/widgets/dharma_card.dart';

class ProviderHubView extends StatelessWidget {
  final String providerName;
  final String providerType;

  const ProviderHubView({
    super.key,
    required this.providerName,
    required this.providerType,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: providerName),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  Text(
                    providerType.toUpperCase(),
                    style: AppTheme.goldLabelStyle,
                  ),
                  const SizedBox(height: 32),
                  _buildLinkButton('Book Shanti Puja', CupertinoIcons.calendar),
                  _buildLinkButton(
                    'Horoscope Reading',
                    CupertinoIcons.chart_bar,
                  ),
                  _buildLinkButton(
                    'Watch Latest Satsang',
                    CupertinoIcons.play_circle,
                  ),
                  _buildLinkButton('Personal Website', CupertinoIcons.link),
                  const SizedBox(height: 40),
                  CupertinoButton(
                    color: AppColors.templeGold,
                    onPressed: () {},
                    child: const Text(
                      'Offer Dakshina',
                      style: TextStyle(color: AppColors.governmentBlue),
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

  Widget _buildLinkButton(String title, IconData icon) {
    return DharmaCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.templeGold),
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
