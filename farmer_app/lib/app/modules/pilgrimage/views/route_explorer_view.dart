import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/modules/pilgrimage/controllers/pilgrimage_controller.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_progress.dart';

class RouteExplorerView extends GetView<PilgrimageController> {
  const RouteExplorerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Route Explorer'),
        backgroundColor: AppColors.governmentBlue,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = controller.selectedRouteData.value;
        if (data == null) {
          return const Center(child: Text('Select a route to explore'));
        }

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              color: AppColors.warmWhite,
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.route.name, style: AppTheme.headlineStyle),
                  const SizedBox(height: 8),
                  Text(data.route.description ?? ''),
                  const SizedBox(height: 16),
                  _buildProgressBar(data.progress),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: data.checkpoints.length,
                itemBuilder: (context, index) {
                  final cp = data.checkpoints[index];
                  final isVisited = data.progress?.completedCheckpointIds.contains(cp.checkpointId) ?? false;
                  return ListTile(
                    leading: Icon(
                      isVisited ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: isVisited ? AppColors.libertyGreen : Colors.grey,
                    ),
                    title: Text(_humanizeTempleUid(cp.templeUid)),
                    subtitle: Text(cp.instructions ?? 'No special instructions'),
                    trailing: isVisited
                      ? const Text('COMPLETED')
                      : ElevatedButton(
                          onPressed: () => _showMarkVisitDialog(context, cp.templeUid),
                          child: const Text('Mark Visit'),
                        ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  String _humanizeTempleUid(String uid) {
    return uid.split('-').map((word) => word.capitalizeFirst).join(' ');
  }

  void _showMarkVisitDialog(BuildContext context, String templeUid) {
    final notesController = TextEditingController();
    final photoUrlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mark Visit to ${_humanizeTempleUid(templeUid)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            TextField(
              controller: photoUrlController,
              decoration: const InputDecoration(labelText: 'Photo URL'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              controller.logVisit(templeUid, notes: notesController.text, photoUrl: photoUrlController.text);
              Get.back();
            },
            child: const Text('Log Visit'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(PilgrimageProgress? progress) {
    final percentage = progress?.percentage ?? 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Progress: ${progress?.completedCheckpoints ?? 0} / ${progress?.totalCheckpoints ?? 0}'),
            Text('${(percentage * 100).toInt()}%'),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: Colors.grey[300],
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.templeGold),
        ),
      ],
    );
  }
}
