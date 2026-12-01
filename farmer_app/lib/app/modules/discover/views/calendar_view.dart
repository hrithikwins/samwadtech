import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cinematic_app_bar.dart';
import '../../../core/widgets/fade_in_entrance.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../data/repositories/availability_repository.dart';

class CalendarView extends StatelessWidget {
  final String providerId;
  final String providerName;

  const CalendarView({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  Widget build(BuildContext context) {
    final repository = AvailabilityRepository();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CinematicSliverAppBar(title: providerName),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInEntrance(
                    child: Text(
                      'AVAILABILITY CALENDAR',
                      style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: repository.getAvailability(providerId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CupertinoActivityIndicator());
                      }
                      final slots = snapshot.data ?? [];
                      return Column(
                        children:
                            slots.asMap().entries.map((entry) {
                              final index = entry.key;
                              final slot = entry.value;
                              final isBooked = slot['isBooked'] as bool;
                              return FadeInEntrance(
                                delay: Duration(milliseconds: 100 * index),
                                child: DharmaCard(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            slot['start']
                                                .toString()
                                                .split(' ')[0],
                                            style: AppTheme.dataStyle,
                                          ),
                                          Text(
                                            '${slot['start'].toString().split(' ')[1].substring(0, 5)} - ${slot['end'].toString().split(' ')[1].substring(0, 5)}',
                                            style: AppTheme.bodyStyle.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      isBooked
                                          ? _buildStatusTag('BOOKED', AppColors.heritageBrownLight)
                                          : CupertinoButton(
                                              padding: const EdgeInsets.symmetric(horizontal: 16),
                                              color: AppColors.governmentBlue,
                                              onPressed: () => Get.snackbar('Request Sent', 'A booking request has been shared.'),
                                              child: const Text('Book', style: TextStyle(color: AppColors.white, fontSize: 12)),
                                            ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AppTheme.labelStyle.copyWith(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
