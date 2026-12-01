import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as webrtc;
import 'package:get/get.dart';
import '../controllers/media_controller.dart';
import '../services/hub_service.dart';

class VideoGrid extends StatelessWidget {
  const VideoGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaController = Get.find<MediaController>();
    final hubService = HubService.to;

    return Obx(() {
      final participants = hubService.participantList;
      final remoteTracks = mediaController.remoteTracks;

      if (participants.isEmpty && mediaController.localStream == null) {
        return const Center(
          child: Text(
            'No video participants',
            style: TextStyle(color: Colors.grey),
          ),
        );
      }

      // Build list of all video sources
      final videoItems = <_VideoItem>[];

      // Add remote participants with video
      for (final participant in participants) {
        if (participant.sessionId == hubService.sessionId) continue;
        if (remoteTracks.containsKey(participant.sessionId)) {
          final renderer = mediaController.getOrCreateRemoteRenderer(participant.sessionId);
          videoItems.add(_VideoItem(
            peerId: participant.sessionId,
            name: participant.displayName,
            renderer: renderer,
            isLocal: false,
          ));
        }
      }

      return Column(
        children: [
          // Remote video grid
          Expanded(
            child: videoItems.isEmpty
                ? const Center(
                    child: Text(
                      'Waiting for others to join...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: videoItems.length > 1 ? 2 : 1,
                      childAspectRatio: 16 / 9,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: videoItems.length,
                    itemBuilder: (context, index) {
                      final item = videoItems[index];
                      return _VideoTile(
                        name: item.name,
                        renderer: item.renderer,
                        isLocal: item.isLocal,
                      );
                    },
                  ),
          ),

          // Local video picture-in-picture
          if (mediaController.localStream != null)
            Positioned(
              right: 16,
              bottom: 16,
              child: _LocalPipVideo(mediaController: mediaController),
            ),
        ],
      );
    });
  }
}

class _VideoItem {
  final String peerId;
  final String name;
  final webrtc.RTCVideoRenderer renderer;
  final bool isLocal;

  _VideoItem({
    required this.peerId,
    required this.name,
    required this.renderer,
    required this.isLocal,
  });
}

class _VideoTile extends StatelessWidget {
  final String name;
  final webrtc.RTCVideoRenderer renderer;
  final bool isLocal;

  const _VideoTile({
    required this.name,
    required this.renderer,
    required this.isLocal,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video
          webrtc.RTCVideoView(
            renderer,
            objectFit: webrtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
          ),
          // Name label
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocalPipVideo extends StatelessWidget {
  final MediaController mediaController;

  const _LocalPipVideo({required this.mediaController});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 90,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (mediaController.localStream != null)
              webrtc.RTCVideoView(
                mediaController.createRenderer()..srcObject = mediaController.localStream,
                objectFit: webrtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              ),
            const Positioned(
              left: 4,
              bottom: 4,
              child: Text(
                'You',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
