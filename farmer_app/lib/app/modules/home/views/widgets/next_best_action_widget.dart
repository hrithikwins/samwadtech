import 'package:flutter/material.dart';
import '../../../../data/models/discovery_engine.dart';

class NextBestActionWidget extends StatelessWidget {
  final List<Recommendation> recommendations;

  const NextBestActionWidget({super.key, required this.recommendations});

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Next Steps for Your Journey',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: recommendations.length,
            itemBuilder: (context, index) {
              final rec = recommendations[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Container(
                  width: 240,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(_getIcon(rec.entityType), size: 20, color: Colors.orange),
                          const SizedBox(width: 8),
                          Text(
                            rec.entityType.name.toUpperCase(),
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        rec.reasons.first.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _getIcon(DiscoveryEntityType type) {
    switch (type) {
      case DiscoveryEntityType.volunteerOpportunity:
        return Icons.volunteer_activism;
      case DiscoveryEntityType.course:
        return Icons.school;
      case DiscoveryEntityType.event:
        return Icons.event;
      case DiscoveryEntityType.temple:
        return Icons.temple_hindu;
      default:
        return Icons.explore;
    }
  }
}
