import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/home/home_journey_aggregate.dart';

class JourneySnapshotWidget extends StatelessWidget {
  final JourneySnapshot snapshot;

  const JourneySnapshotWidget({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Journey Snapshot',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.0,
            children: [
              _buildStatCard('Orgs', snapshot.organizationsFollowed.toString(), Icons.account_balance),
              _buildStatCard('Seva', '${snapshot.volunteerHours}h', Icons.volunteer_activism),
              _buildStatCard('Yatras', snapshot.pilgrimagesCompleted.toString(), Icons.map),
              _buildStatCard('Learning', snapshot.coursesInProgress.toString(), Icons.menu_book),
              _buildStatCard('Badges', snapshot.achievementsUnlocked.toString(), Icons.emoji_events),
              _buildStatCard('Sanghas', snapshot.communitiesJoined.toString(), Icons.groups),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: AppColors.governmentBlue),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
