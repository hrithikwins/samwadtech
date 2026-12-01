import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/realtime_communication_service.dart';

class CoPresenceIndicator extends StatefulWidget {
  final String pageKey;
  final String itemLabel;

  const CoPresenceIndicator({
    super.key,
    required this.pageKey,
    required this.itemLabel,
  });

  @override
  State<CoPresenceIndicator> createState() => _CoPresenceIndicatorState();
}

class _CoPresenceIndicatorState extends State<CoPresenceIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Widget _buildShapeAvatar(String name, String? mode, double size) {
    final firstLetter = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final lowerMode = (mode ?? '').toLowerCase();

    Color color = AppColors.governmentBlue;
    if (lowerMode.contains('pilgrim')) color = AppColors.libertyGreen;
    if (lowerMode.contains('seeker')) color = AppColors.templeGold;
    if (lowerMode.contains('volunteer')) color = const Color(0xFF7B1FA2);
    if (lowerMode.contains('teacher') || lowerMode.contains('swami')) color = Colors.orange;
    if (lowerMode.contains('temple')) color = const Color(0xFFC62828);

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
          border: Border.all(color: Colors.white, width: 1.5),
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
              border: Border.all(color: Colors.white, width: 1.5),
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
          border: Border.all(color: Colors.white, width: 1.5),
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
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: textChild,
      );
    }
  }

  void _showVoiceSettingsBottomSheet(List<Map<String, dynamic>> onlineUsers) {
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
                Text(
                  'Co-presence Voice Channel (${onlineUsers.length})',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Audio settings buttons
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.searchBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Obx(() => ElevatedButton.icon(
                      onPressed: () {
                        rcs.isMuted.value = !rcs.isMuted.value;
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: rcs.isMuted.value ? Colors.red.shade100 : Colors.green.shade100,
                        foregroundColor: rcs.isMuted.value ? Colors.red.shade800 : Colors.green.shade800,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(rcs.isMuted.value ? Icons.mic_off : Icons.mic),
                      label: Text(rcs.isMuted.value ? 'Unmute' : 'Mute', style: const TextStyle(fontWeight: FontWeight.bold)),
                    )),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(() => ElevatedButton.icon(
                      onPressed: () {
                        rcs.isDeafened.value = !rcs.isDeafened.value;
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: rcs.isDeafened.value ? Colors.red.shade100 : AppColors.blueLight,
                        foregroundColor: rcs.isDeafened.value ? Colors.red.shade800 : AppColors.governmentBlue,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(rcs.isDeafened.value ? Icons.headset_off : Icons.headset),
                      label: Text(rcs.isDeafened.value ? 'Undeafen' : 'Deafen', style: const TextStyle(fontWeight: FontWeight.bold)),
                    )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: Get.height * 0.35),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: onlineUsers.length,
                itemBuilder: (context, index) {
                  final user = onlineUsers[index];
                  final name = user['name'] ?? 'Dharma Seeker';
                  final mode = user['mode'] ?? 'Pilgrim';
                  return ListTile(
                    leading: _buildShapeAvatar(name, mode, 36),
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(mode),
                    trailing: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFF198754),
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rcs = RealtimeCommunicationService.to;
    return Obx(() {
      final realOnlineUsers = rcs.presenceData.values.toList();
      if (realOnlineUsers.isEmpty) {
        return const SizedBox.shrink();
      }

      final count = realOnlineUsers.length;
      final displayUsers = realOnlineUsers.take(3).toList();
      final extraCount = count - displayUsers.length;

      return GestureDetector(
        onTap: () {
          final usersList = realOnlineUsers.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          _showVoiceSettingsBottomSheet(usersList);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.governmentBlue.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.governmentBlue.withOpacity(0.08)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF10B981).withOpacity(0.3 + (0.7 * _pulseController.value)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withOpacity(0.4 * _pulseController.value),
                          blurRadius: 6,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              // Stacked avatars
              SizedBox(
                height: 24,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < displayUsers.length; i++)
                      Align(
                        widthFactor: 0.65,
                        child: _buildShapeAvatar(
                          displayUsers[i]['name'] ?? 'Seeker',
                          displayUsers[i]['mode'] ?? 'Pilgrim',
                          24,
                        ),
                      ),
                    if (extraCount > 0)
                      Align(
                        widthFactor: 0.65,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade800,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Center(
                            child: Text(
                              '+$extraCount',
                              style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Mic / Headphone status indicators
              if (rcs.isMuted.value || rcs.isDeafened.value) ...[
                if (rcs.isMuted.value)
                  const Icon(Icons.mic_off, color: Colors.redAccent, size: 14),
                if (rcs.isDeafened.value)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Icon(Icons.headset_off, color: Colors.redAccent, size: 14),
                  ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  '$count online with you at ${widget.itemLabel}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.governmentBlue.withOpacity(0.8),
                    fontFamily: 'Outfit',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
