import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/dharma_empty_state.dart';
import 'package:get_storage/get_storage.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../sangha/controllers/sangha_controller.dart';
import '../../sangha/views/custom_chat_view.dart';

class BuddiesSheet extends StatefulWidget {
  const BuddiesSheet({super.key});

  static void show() {
    Get.bottomSheet(
      const BuddiesSheet(),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      elevation: 0,
    );
  }

  @override
  State<BuddiesSheet> createState() => _BuddiesSheetState();
}

class _BuddiesSheetState extends State<BuddiesSheet> {
  final _searchQuery = ''.obs;

  String _getUserId() {
    try {
      final auth = Get.find<AuthController>();
      final id = auth.currentUserId;
      if (id.isNotEmpty) return id;
    } catch (_) {}
    try {
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null && id.toString().isNotEmpty) {
        return id.toString();
      }
    } catch (_) {}
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final rcs = RealtimeCommunicationService.to;
    final buddies = rcs.presenceData;
    final currentUserId = _getUserId();
    final sanghaCtrl = Get.isRegistered<SanghaController>() ? Get.find<SanghaController>() : null;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dharma Buddies Nearby', style: DharmaTypography.h2(text: 'Dharma Buddies Nearby', color: AppColors.textPrimary)),
                    Obx(() => Text('${buddies.length} souls present', style: DharmaTypography.body(fontSize: 14, color: AppColors.textTertiary))),
                  ],
                ),
              ),
              Obx(() {
                if (rcs.socketConnected.value) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFF198754).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.wifi, size: 14, color: Color(0xFF198754)),
                      const SizedBox(width: 4),
                      Text('Live', style: DharmaTypography.caption(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF198754))),
                    ]),
                  );
                }
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFE85A25).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.wifi_off, size: 14, color: Color(0xFFE85A25)),
                    const SizedBox(width: 4),
                    Text('Offline', style: DharmaTypography.caption(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFE85A25))),
                  ]),
                );
              }),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
              onChanged: (val) => _searchQuery.value = val.trim().toLowerCase(),
              decoration: InputDecoration(
                hintText: 'Search by name, mode...',
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textTertiary),
                fillColor: AppColors.textTertiary.withOpacity(0.08),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                final filteredBuddies = buddies.entries.where((entry) {
                  if (_searchQuery.value.isEmpty) return true;
                  final buddy = entry.value;
                  if (buddy is! Map) return false;
                  final name = (buddy['name'] as String? ?? '').toLowerCase();
                  final mode = (buddy['mode'] as String? ?? '').toLowerCase();
                  final distance = (buddy['distance'] as String? ?? '').toLowerCase();
                  final query = _searchQuery.value;
                  return name.contains(query) || mode.contains(query) || distance.contains(query);
                }).toList();

                if (buddies.isEmpty) {
                  return ListView(
                    controller: scrollController,
                    children: [
                      const SizedBox(height: 40),
                      DharmaEmptyState(
                        icon: Icons.people_outline,
                        title: 'No Dharma Buddies Nearby',
                        description: 'Connect with fellow seekers and pilgrims active in your kshetra.',
                        buttonLabel: 'Retry Connection',
                        onButtonPressed: () => rcs.reconnect(),
                      ),
                    ],
                  );
                }

                if (filteredBuddies.isEmpty) {
                  return ListView(
                    controller: scrollController,
                    children: [
                      const SizedBox(height: 40),
                      DharmaEmptyState(
                        icon: Icons.search_off_outlined,
                        title: 'No Matching Seekers',
                        description: 'No buddies found matching "${_searchQuery.value}". Try another name.',
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  controller: scrollController,
                  itemCount: filteredBuddies.length,
                  itemBuilder: (_, i) {
                    // Force reactivity for pending & accepted tracking
                    final _ = sanghaCtrl?.pendingRequestTargets.length;
                    final __ = sanghaCtrl?.acceptedConnections.length;

                    final entry = filteredBuddies[i];
                    final key = entry.key;
                    final raw = entry.value;
                    if (raw is! Map) return const SizedBox.shrink();
                    final buddy = raw as Map<String, dynamic>;
                    final name = buddy['name'] as String? ?? 'Anonymous Seeker';
                    final distance = buddy['distance'] as String? ?? '';
                    final mode = buddy['mode'] as String? ?? 'Seeker';

                    // Determine connection state
                    final isConnected = sanghaCtrl != null && sanghaCtrl.acceptedConnections.contains(key);
                    final isPending = !isConnected && sanghaCtrl != null && sanghaCtrl.pendingRequestTargets.contains(key);
                    final isSelf = key == currentUserId;

                    Color stateColor;
                    IconData stateIcon;
                    if (isConnected) {
                      stateColor = const Color(0xFF198754);
                      stateIcon = Icons.check_circle;
                    } else if (isPending) {
                      stateColor = Colors.orange;
                      stateIcon = Icons.check;
                    } else {
                      stateColor = AppColors.governmentBlue;
                      stateIcon = Icons.person_add_alt_1;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DharmaCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: stateColor.withOpacity(0.08),
                              child: Icon(
                                isConnected
                                    ? Icons.check_circle
                                    : (isPending ? Icons.lock_outline : Icons.person),
                                color: stateColor,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(name, style: DharmaTypography.body(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                                      ),
                                      if (isConnected)
                                        Padding(
                                          padding: const EdgeInsets.only(left: 4),
                                          child: Icon(Icons.check_circle, size: 14, color: stateColor),
                                        )
                                      else if (isPending)
                                        Padding(
                                          padding: const EdgeInsets.only(left: 4),
                                          child: Icon(Icons.lock, size: 14, color: Colors.orange.shade400),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Builder(builder: (context) {
                                    final onlineAtStr = buddy['online_at'] as String? ?? '';
                                    final locationName = buddy['location_name'] as String? ?? '';
                                    String subtitleStr;
                                    if (isConnected) {
                                      subtitleStr = 'Connected';
                                    } else if (isPending) {
                                      subtitleStr = 'Request sent';
                                    } else if (onlineAtStr.isNotEmpty && locationName.isNotEmpty) {
                                      try {
                                        final dt = DateTime.parse(onlineAtStr).toLocal();
                                        final hour = dt.hour.toString().padLeft(2, '0');
                                        final minute = dt.minute.toString().padLeft(2, '0');
                                        subtitleStr = 'last seen at $hour:$minute at $locationName';
                                      } catch (_) {
                                        subtitleStr = 'last seen at $locationName';
                                      }
                                    } else if (locationName.isNotEmpty) {
                                      subtitleStr = 'last seen at $locationName';
                                    } else {
                                      subtitleStr = mode;
                                    }
                                    return Text(subtitleStr, style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary));
                                  }),
                                ],
                              ),
                            ),
                            if (isSelf)
                              const SizedBox(width: 40, height: 40)
                            else
                              OutlinedButton(
                                onPressed: () {
                                  Get.back(); // Close buddies sheet
                                  Get.to(() => CustomChatView(
                                    entity: {
                                      'entity_id': key,
                                      'entity_type': 'buddy',
                                      'name': name,
                                      '_is_accepted': true,
                                      'mode': mode,
                                      'distance': distance,
                                    },
                                  ));
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.governmentBlue,
                                  side: const BorderSide(color: AppColors.governmentBlue),
                                  shape: const CircleBorder(),
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(40, 40),
                                ),
                                child: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
