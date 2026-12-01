import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../activity_center/controllers/activity_center_controller.dart';

class ActivityCenterView extends GetView<ActivityCenterController> {
  const ActivityCenterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Center'),
      ),
      body: Obx(() {
        if (controller.activities.isEmpty) {
          return const Center(child: Text('No recent activity'));
        }
        return ListView.builder(
          itemCount: controller.activities.length,
          itemBuilder: (context, index) {
            final activity = controller.activities[index];
            return ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: Text(activity['title'] ?? 'Achievement Unlocked!'),
              subtitle: Text(activity['description'] ?? 'You have reached a new milestone.'),
              trailing: Text(activity['time'] ?? 'Just now'),
            );
          },
        );
      }),
    );
  }
}
