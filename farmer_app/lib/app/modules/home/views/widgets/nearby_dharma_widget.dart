import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../data/models/discovery_engine.dart';

class NearbyDharmaWidget extends StatelessWidget {
  final List<NearbyEntity> entities;

  const NearbyDharmaWidget({super.key, required this.entities});

  @override
  Widget build(BuildContext context) {
    if (entities.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Dharma Nearby',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entities.length,
          itemBuilder: (context, index) {
            final entity = entities[index];
            final name = entity.contextualData['name'] ?? 'Sacred Place';
            final entityId = entity.entityId;
            final hubRoute = _toHubRoute(entity.entityType);
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.shade50,
                child: Icon(_getIcon(entity.entityType), color: Colors.teal),
              ),
              title: Text(name),
              subtitle: Text('${(entity.distanceInMeters / 1000).toStringAsFixed(1)} km away'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                if (entityId.isNotEmpty && hubRoute != null) {
                  Get.toNamed('$hubRoute/$entityId');
                }
              },
            );
          },
        ),
      ],
    );
  }

  IconData _getIcon(DiscoveryEntityType type) {
    switch (type) {
      case DiscoveryEntityType.temple:
        return Icons.temple_hindu;
      case DiscoveryEntityType.event:
        return Icons.event;
      default:
        return Icons.location_on;
    }
  }

  String? _toHubRoute(DiscoveryEntityType type) {
    switch (type) {
      case DiscoveryEntityType.temple:
        return '/hub/temple';
      case DiscoveryEntityType.ashram:
        return '/hub/ashram';
      case DiscoveryEntityType.matha:
      case DiscoveryEntityType.mission:
      case DiscoveryEntityType.trust:
        return '/hub/temple';
      case DiscoveryEntityType.event:
        return '/hub/event';
      case DiscoveryEntityType.community:
        return '/hub/study-circle';
      case DiscoveryEntityType.teacher:
      case DiscoveryEntityType.pandit:
      case DiscoveryEntityType.astrologer:
      case DiscoveryEntityType.yogaTeacher:
      case DiscoveryEntityType.ayurvedacharya:
        return '/hub/teacher';
      default:
        return null;
    }
  }
}
