import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../entity_hub/entity_hub_config.dart';
import '../entity_hub/entity_type.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class BottomSheetHost {
  static void showEntityPreview({
    required EntityType type,
    required String id,
    required String name,
    String? subtitle,
    String? imageUrl,
    VoidCallback? onViewDetails,
  }) {
    Get.bottomSheet(
      EntityPreviewSheet(
        type: type,
        id: id,
        name: name,
        subtitle: subtitle,
        imageUrl: imageUrl,
        onViewDetails: onViewDetails,
      ),
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }
}

class EntityPreviewSheet extends StatelessWidget {
  final EntityType type;
  final String id;
  final String name;
  final String? subtitle;
  final String? imageUrl;
  final VoidCallback? onViewDetails;

  const EntityPreviewSheet({
    super.key,
    required this.type,
    required this.id,
    required this.name,
    this.subtitle,
    this.imageUrl,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final config = EntityHubConfig.defaults[type]!;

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
                  color: config.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(config.icon, color: config.accentColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTheme.headlineStyle.copyWith(fontSize: 20)),
                    if (subtitle != null)
                      Text(subtitle!, style: AppTheme.labelStyle.copyWith(fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton.filled(
              onPressed: () {
                Get.back();
                if (onViewDetails != null) {
                  onViewDetails!();
                } else {
                  Get.toNamed('${type.routePrefix}/$id');
                }
              },
              child: Text('View ${config.title} Details'),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
