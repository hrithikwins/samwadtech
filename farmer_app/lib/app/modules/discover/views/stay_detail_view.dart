import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';

class StayDetailView extends StatelessWidget {
  final Map<String, dynamic> stay;
  const StayDetailView({super.key, required this.stay});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: stay['name']),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildGallery(),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FadeInEntrance(
                        child: Text(
                          'Mindful Sanctuary',
                          style: AppTheme.goldLabelStyle.copyWith(
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(stay['description'], style: AppTheme.bodyStyle),
                      const SizedBox(height: 40),
                      _buildBookingCard(),
                      const SizedBox(height: 40),
                      _buildAmenities(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGallery() {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(stay['imageUrl']),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildBookingCard() {
    return DharmaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('₹${stay['price']} / Night', style: AppTheme.headlineStyle.copyWith(fontSize: 20)),
              const Icon(CupertinoIcons.calendar, color: AppColors.templeGold),
            ],
          ),
          const SizedBox(height: 24),
          CupertinoButton(
            color: AppColors.governmentBlue,
            onPressed: () => Get.snackbar('Reservation', 'Your booking request is being verified.'),
            child: const Text('Confirm Stay', style: TextStyle(color: AppColors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenities() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: ['Satvik Food', 'Yoga Hall', 'River View', 'Library']
          .map((a) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(a, style: AppTheme.dataStyle),
              ))
          .toList(),
    );
  }
}
