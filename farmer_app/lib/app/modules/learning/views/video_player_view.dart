import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/video_player_controller.dart';
import '../../../data/models/learning/learning_models.dart';

class VideoPlayerView extends GetView<VideoPlayerController> {
  const VideoPlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Obx(() => Text(controller.video.value?.title ?? 'Video', style: const TextStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600, fontFamily: 'Outfit', fontSize: 16))),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        surfaceTintColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.video.value == null) return const SizedBox.shrink();
        final v = controller.video.value;
        if (v == null) return _buildError();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPlayerArea(),
              const SizedBox(height: 20),
              _buildInfo(v),
              const SizedBox(height: 20),
              _buildProgressSlider(v),
              const SizedBox(height: 20),
              _buildMarkComplete(),
              const SizedBox(height: 20),
              if (v.transcript != null) _buildTranscript(v.transcript!),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 56, color: AppColors.governmentBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('Could not load video', style: TextStyle(fontSize: 16, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerArea() {
    return GestureDetector(
      onTap: () => controller.isPlaying.value ? controller.pause() : controller.play(),
      child: Container(
        width: double.infinity,
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.black,
        ),
        alignment: Alignment.center,
        child: Obx(() => Icon(
          controller.isPlaying.value ? Icons.pause_circle_filled : Icons.play_circle_fill,
          size: 64,
          color: Colors.white.withOpacity(0.8),
        )),
      ),
    );
  }

  Widget _buildInfo(VideoTutorial v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(v.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20, color: AppColors.textPrimary, fontFamily: 'Outfit')),
        const SizedBox(height: 6),
        if (v.instructorName != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(v.instructorName!, style: const TextStyle(fontSize: 15, color: AppColors.textTertiary)),
          ),
        Row(
          children: [
            const Icon(Icons.access_time, size: 16, color: AppColors.textTertiary),
            const SizedBox(width: 4),
            Text(v.durationFormatted, style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
            const SizedBox(width: 16),
            if (v.language != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: AppColors.governmentBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
                child: Text(v.language!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.governmentBlue)),
              ),
          ],
        ),
        if (v.description != null) ...[
          const SizedBox(height: 12),
          Text(v.description!, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        ],
      ],
    );
  }

  Widget _buildProgressSlider(VideoTutorial v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatDuration(controller.position.value), style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
            Text(v.durationFormatted, style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
          ],
        )),
        Obx(() => Slider(
          value: controller.position.value.clamp(0, v.durationSec ?? 0).toDouble(),
          max: (v.durationSec ?? 1).toDouble(),
          activeColor: AppColors.governmentBlue,
          inactiveColor: const Color(0xFFEEEEEE),
          onChanged: (val) => controller.seekTo(val.toInt()),
        )),
      ],
    );
  }

  Widget _buildMarkComplete() {
    return SizedBox(
      width: double.infinity,
      child: Obx(() => ElevatedButton.icon(
        onPressed: controller.markComplete,
        icon: Icon(controller.isCompleted.value ? Icons.check_circle : Icons.check_circle_outline),
        label: Text(controller.isCompleted.value ? 'Completed' : 'Mark Complete', style: const TextStyle(fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: controller.isCompleted.value ? const Color(0xFF198754) : AppColors.governmentBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      )),
    );
  }

  Widget _buildTranscript(String transcript) {
    return ExpansionTile(
      title: const Text('Transcript', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      iconColor: AppColors.textTertiary,
      collapsedIconColor: AppColors.textTertiary,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(transcript, style: const TextStyle(fontSize: 13, color: AppColors.textTertiary)),
      ],
    );
  }

  String _formatDuration(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
