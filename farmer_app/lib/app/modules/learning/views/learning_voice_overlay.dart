import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/realtime_communication_service.dart';

class LearningVoiceOverlay extends StatefulWidget {
  const LearningVoiceOverlay({super.key});

  @override
  State<LearningVoiceOverlay> createState() => _LearningVoiceOverlayState();
}

class _LearningVoiceOverlayState extends State<LearningVoiceOverlay> with SingleTickerProviderStateMixin {
  final RxDouble _x = 20.0.obs;
  final RxDouble _y = 580.0.obs;
  final RxBool _isJoined = false.obs;
  final RxBool _isMinimized = false.obs;
  final RxString _selectedChannelId = 'sanskrit'.obs;

  late AnimationController _speakingController;

  static const List<Map<String, String>> voiceChannels = [
    {
      'id': 'sanskrit',
      'name': 'Sanskrit Shala',
      'route': '/learning/sanskrit',
      'mode': 'Sanskrit Seeker',
    },
    {
      'id': 'scriptures',
      'name': 'Scriptures Study',
      'route': '/learning/scriptures',
      'mode': 'Pilgrim',
    },
    {
      'id': 'stotrams',
      'name': 'Stotram Chanting',
      'route': '/learning/stotrams',
      'mode': 'Aarti Visitor',
    },
    {
      'id': 'quizzes',
      'name': 'Quiz Room',
      'route': '/learning/quizzes',
      'mode': 'Japa Seeker',
    },
    {
      'id': 'flashcards',
      'name': 'Flashcard Hall',
      'route': '/learning/flashcards',
      'mode': 'Meditation Seeker',
    },
    {
      'id': 'videos',
      'name': 'Video Lecture Room',
      'route': '/learning/videos',
      'mode': 'Temple Volunteer',
    },
  ];

  @override
  void initState() {
    super.initState();
    _speakingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _speakingController.dispose();
    super.dispose();
  }

  bool get _isLearningRoute {
    if (!Get.isRegistered<RealtimeCommunicationService>()) return false;
    final route = RealtimeCommunicationService.to.currentRoute.value;
    return route.startsWith('/learning') || route.startsWith('/hub');
  }

  bool get _isDetailRoute {
    if (!Get.isRegistered<RealtimeCommunicationService>()) return false;
    final route = RealtimeCommunicationService.to.currentRoute.value;
    return route.contains('/course/') ||
        route.contains('/chapters') ||
        route.contains('/verses') ||
        route.contains('/lesson') ||
        route.contains('/flashcard') ||
        route.contains('/quiz') ||
        route.contains('/stotram/');
  }

  Widget _buildShapeAvatar(String name, String? mode, double size, {bool isSpeaking = false}) {
    final firstLetter = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final lowerMode = (mode ?? '').toLowerCase();

    Color color = AppColors.governmentBlue;
    if (lowerMode.contains('pilgrim')) color = AppColors.libertyGreen;
    if (lowerMode.contains('seeker')) color = AppColors.templeGold;
    if (lowerMode.contains('volunteer')) color = const Color(0xFF7B1FA2);
    if (lowerMode.contains('teacher') || lowerMode.contains('swami')) color = Colors.orange;
    if (lowerMode.contains('temple')) color = const Color(0xFFC62828);

    return AnimatedBuilder(
      animation: _speakingController,
      builder: (context, child) {
        final borderWeight = isSpeaking ? (2.0 + 3.0 * _speakingController.value) : 1.5;
        final borderColor = isSpeaking ? const Color(0xFF10B981) : Colors.white;

        Widget textChild = Center(
          child: Text(
            firstLetter,
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.45,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

        if (lowerMode.contains('seeker')) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(size * 0.25),
              border: Border.all(color: borderColor, width: borderWeight),
            ),
            child: textChild,
          );
        } else if (lowerMode.contains('volunteer')) {
          return Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            child: Transform.rotate(
              angle: 0.785398,
              child: Container(
                width: size * 0.8,
                height: size * 0.8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(size * 0.1),
                  border: Border.all(color: borderColor, width: borderWeight),
                ),
                child: Transform.rotate(
                  angle: -0.785398,
                  child: textChild,
                ),
              ),
            ),
          );
        } else if (lowerMode.contains('teacher') || lowerMode.contains('swami')) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(size * 0.45),
                bottomRight: Radius.circular(size * 0.45),
                topRight: Radius.circular(size * 0.15),
                bottomLeft: Radius.circular(size * 0.15),
              ),
              border: Border.all(color: borderColor, width: borderWeight),
            ),
            child: textChild,
          );
        } else {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: borderWeight),
            ),
            child: textChild,
          );
        }
      },
    );
  }

  void _showChannelsBottomSheet() {
    final rcs = RealtimeCommunicationService.to;
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select Voice Channel',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.governmentBlue),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: voiceChannels.map((ch) {
                  final isCurrent = _isJoined.value && _selectedChannelId.value == ch['id'];
                  return ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isCurrent ? Colors.green.shade50 : AppColors.governmentBlue.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.volume_up,
                        color: isCurrent ? Colors.green : AppColors.governmentBlue,
                      ),
                    ),
                    title: Text(ch['name']!, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(isCurrent ? 'Connected' : 'Tap to join'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Get.back(); // close sheets
                      _selectedChannelId.value = ch['id']!;
                      _isJoined.value = true;
                      rcs.joinLearningVoiceChannel(ch['id']!);
                      Get.toNamed(ch['route']!);
                      _showVoiceSettingsBottomSheet();
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVoiceSettingsBottomSheet() {
    final rcs = RealtimeCommunicationService.to;
    final ch = voiceChannels.firstWhere((element) => element['id'] == _selectedChannelId.value);

    _isMinimized.value = false;

    Get.bottomSheet(
      isDismissible: true,
      enableDrag: true,
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Obx(() {
          final online = rcs.presenceData.values.toList();
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ch['name']!,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.circle, color: Color(0xFF10B981), size: 10),
                          const SizedBox(width: 4),
                          Text('${online.length + 1} connected', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.minimize_rounded),
                        onPressed: () {
                          _isMinimized.value = true;
                          Get.back();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.call_end, color: Colors.red),
                        onPressed: () {
                          _isJoined.value = false;
                          rcs.leaveLearningVoiceChannel();
                          Get.back();
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Deafen & Mute Controls
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.searchBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => rcs.isMuted.value = !rcs.isMuted.value,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: rcs.isMuted.value ? Colors.red.shade100 : Colors.green.shade100,
                          foregroundColor: rcs.isMuted.value ? Colors.red.shade800 : Colors.green.shade800,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: Icon(rcs.isMuted.value ? Icons.mic_off : Icons.mic),
                        label: Text(rcs.isMuted.value ? 'Unmute' : 'Mute', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => rcs.isDeafened.value = !rcs.isDeafened.value,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: rcs.isDeafened.value ? Colors.red.shade100 : AppColors.blueLight,
                          foregroundColor: rcs.isDeafened.value ? Colors.red.shade800 : AppColors.governmentBlue,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: Icon(rcs.isDeafened.value ? Icons.headset_off : Icons.headset),
                        label: Text(rcs.isDeafened.value ? 'Undeafen' : 'Deafen', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Active Speakers & Members', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              // Members list
              SizedBox(
                height: 70,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    // You
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _buildShapeAvatar('You', ch['mode'], 42),
                              if (rcs.isMuted.value)
                                const Positioned(
                                  bottom: -2,
                                  right: -2,
                                  child: CircleAvatar(
                                    radius: 8,
                                    backgroundColor: Colors.red,
                                    child: Icon(Icons.mic_off, color: Colors.white, size: 10),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text('You', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    // Other active members
                    ...online.map((user) {
                      final name = user['name'] ?? 'Seeker';
                      final mode = user['mode'] ?? 'Pilgrim';
                      final userId = user['user_id']?.toString() ?? '';
                      final isSpeaking = userId.isNotEmpty && rcs.activeSpeakers.contains(userId);
                      return Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                _buildShapeAvatar(name, mode, 42, isSpeaking: isSpeaking),
                                if (isSpeaking)
                                  const Positioned(
                                    bottom: -2,
                                    right: -2,
                                    child: CircleAvatar(
                                      radius: 8,
                                      backgroundColor: Colors.green,
                                      child: Icon(Icons.volume_up, color: Colors.white, size: 10),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 50,
                              child: Text(
                                name,
                                style: const TextStyle(fontSize: 10, overflow: TextOverflow.ellipsis),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<RealtimeCommunicationService>()) {
      return const SizedBox.shrink();
    }
    return Obx(() {
      if (!Get.isRegistered<RealtimeCommunicationService>()) {
        return const SizedBox.shrink();
      }
      if (!_isLearningRoute) return const SizedBox.shrink();

      final rcs = RealtimeCommunicationService.to;
      final online = rcs.presenceData.values.toList();
      final ch = voiceChannels.firstWhere((element) => element['id'] == _selectedChannelId.value);

      return Stack(
        children: [
          // Fading Messages Bubble on the right
          Positioned(
            right: 16,
            top: Get.height * 0.22,
            width: Get.width * 0.52,
            child: Material(
              color: Colors.transparent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: rcs.fadingBubbles.map((b) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          b['name'] ?? 'Pilgrim',
                          style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          b['text'] ?? '',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Floating UI states
          if (_isJoined.value && _isMinimized.value)
            // Minimized Pinned bottom status bar (directly above navigation)
            Positioned(
              bottom: 80,
              left: 16,
              right: 16,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.governmentBlue,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, spreadRadius: 1)],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.circle, color: Color(0xFF10B981), size: 10),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${ch['name']} (${online.length + 1} online)',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                      ),
                      IconButton(
                        icon: Icon(rcs.isMuted.value ? Icons.mic_off : Icons.mic, color: Colors.white, size: 18),
                        onPressed: () => rcs.isMuted.value = !rcs.isMuted.value,
                      ),
                      IconButton(
                        icon: Icon(rcs.isDeafened.value ? Icons.headset_off : Icons.headset, color: Colors.white, size: 18),
                        onPressed: () => rcs.isDeafened.value = !rcs.isDeafened.value,
                      ),
                      IconButton(
                        icon: const Icon(Icons.open_in_full_rounded, color: Colors.white, size: 18),
                        onPressed: _showVoiceSettingsBottomSheet,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (_isDetailRoute)
            // Side Arrow shape on left margin when navigating detail sub-pages
            Positioned(
              left: -15,
              top: Get.height * 0.45,
              child: Material(
                color: Colors.transparent,
                child: GestureDetector(
                  onTap: () {
                    if (_isJoined.value) {
                      _showVoiceSettingsBottomSheet();
                    } else {
                      _showChannelsBottomSheet();
                    }
                  },
                  child: Container(
                    width: 44,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.governmentBlue,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(24),
                        bottomRight: Radius.circular(24),
                      ),
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, spreadRadius: 1)],
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 4),
                    child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                  ),
                ),
              ),
            )
          else
            // Draggable FAB (centered/drag-bound)
            Positioned(
              left: _x.value,
              top: _y.value,
              child: Material(
                color: Colors.transparent,
                child: GestureDetector(
                  onPanUpdate: (details) {
                    _x.value = (_x.value + details.delta.dx).clamp(10, Get.width - 160);
                    _y.value = (_y.value + details.delta.dy).clamp(60, Get.height - 150);
                  },
                  onTap: () {
                    if (_isJoined.value) {
                      _showVoiceSettingsBottomSheet();
                    } else {
                      _showChannelsBottomSheet();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.governmentBlue,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, spreadRadius: 1)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.circle, color: Color(0xFF10B981), size: 10),
                        const SizedBox(width: 8),
                        Text(
                          _isJoined.value ? 'Voice Live' : 'Voice Channels',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        if (rcs.isMuted.value || rcs.isDeafened.value) ...[
                          const SizedBox(width: 6),
                          if (rcs.isMuted.value)
                            const Icon(Icons.mic_off, color: Colors.redAccent, size: 14),
                          if (rcs.isDeafened.value)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(Icons.headset_off, color: Colors.redAccent, size: 14),
                            ),
                        ],
                        const SizedBox(width: 10),
                        // Mini Avatars group overlap
                        SizedBox(
                          height: 22,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Align(
                                widthFactor: 0.65,
                                child: _buildShapeAvatar('You', ch['mode'], 20),
                              ),
                              for (int i = 0; i < min(online.length, 2); i++)
                                Align(
                                  widthFactor: 0.65,
                                  child: _buildShapeAvatar(
                                    online[i]['name'] ?? 'Seeker',
                                    online[i]['mode'] ?? 'Pilgrim',
                                    20,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
