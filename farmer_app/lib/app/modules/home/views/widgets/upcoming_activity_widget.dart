import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../data/models/home/home_journey_aggregate.dart';

class UpcomingActivityWidget extends StatelessWidget {
  final List<UpcomingActivity> activities;

  const UpcomingActivityWidget({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Upcoming Commitments',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activities.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final act = activities[index];
              final route = _activityRoute(act);
              return ListTile(
                title: Text(act.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${act.type} • ${act.location}'),
                trailing: Text(
                  _formatDate(act.startTime),
                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  if (route != null) {
                    Get.toNamed(route);
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String? _activityRoute(UpcomingActivity act) {
    switch (act.type.toUpperCase()) {
      case 'EVENT':
        return '/hub/event/${act.id}';
      case 'COURSE':
        return '/learning/course/${act.id}';
      case 'VOLUNTEER':
        return '/volunteer-pool';
      default:
        return null;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }
}
