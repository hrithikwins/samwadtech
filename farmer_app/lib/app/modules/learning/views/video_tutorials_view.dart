import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/co_presence_indicator.dart';
import '../controllers/video_tutorials_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class VideoTutorialsView extends GetView<VideoTutorialsController> {
  const VideoTutorialsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Videos', style: TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        final items = controller.videos;
        if (items.isEmpty && controller.isLoading.value) return const SizedBox.shrink();
        return RefreshIndicator(
          onRefresh: controller.fetch,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const CoPresenceIndicator(pageKey: 'videos_list', itemLabel: 'video'),
              const SizedBox(height: 16),
              if (items.isEmpty)
                _buildEmpty()
              else
                ...items.map((v) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _VideoCard(video: v),
                  )),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            Icon(Icons.ondemand_video, size: 64, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('No videos available', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final VideoTutorial video;
  const _VideoCard({required this.video});

  @override
  Widget build(BuildContext context) {
    return DharmaCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('/learning/videos/${video.id}/play'),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: const Color(0xFFE85A25).withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.play_circle_fill, color: Color(0xFFE85A25), size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(video.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (video.instructorName != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(video.instructorName!, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (video.durationSec != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                        child: Text(video.durationFormatted, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.governmentBlue)),
                      ),
                    if (video.difficulty != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: const Color(0xFF198754).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(['Easy', 'Medium', 'Hard', 'Master'].elementAt(video.difficulty! - 1), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF198754))),
                      ),
                    if (video.completed)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: const Color(0xFF198754).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: const Text('Done', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF198754))),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        ],
      ),
    );
  }
}
