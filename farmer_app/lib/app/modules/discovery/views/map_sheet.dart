import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class MapSheet extends StatelessWidget {
  final Map<String, dynamic> marker;

  const MapSheet({super.key, required this.marker});

  static void show(Map<String, dynamic> marker) {
    Get.bottomSheet(
      MapSheet(marker: marker),
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = marker['name']?.toString() ?? 'Sacred Site';
    final deity = marker['deity']?.toString();
    final city = marker['city']?.toString();
    final state = marker['state']?.toString();
    final description = marker['description']?.toString();
    final uid = marker['uid']?.toString() ?? marker['id']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.heritageBrownLight.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.templeGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(CupertinoIcons.building_2_fill, color: AppColors.templeGold, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTheme.headlineStyle.copyWith(fontSize: 20)),
                    if (city != null)
                      Text(
                        '$city${state != null ? ", $state" : ''}',
                        style: AppTheme.labelStyle.copyWith(fontSize: 13),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (deity != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(CupertinoIcons.star_fill, size: 14, color: AppColors.templeGold),
                const SizedBox(width: 6),
                Text('Deity: $deity', style: AppTheme.bodyStyle.copyWith(fontSize: 13)),
              ],
            ),
          ],
          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              description,
              style: AppTheme.bodyStyle.copyWith(height: 1.4, fontSize: 13),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton.filled(
              onPressed: () {
                Get.back();
                if (uid.isNotEmpty) {
                  Get.toNamed('/hub/temple/$uid', arguments: {
                    'id': uid,
                    'name': name,
                    'lat': marker['lat'],
                    'lng': marker['lng'],
                  });
                }
              },
              child: const Text('View Details'),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
