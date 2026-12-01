import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/dharma_card.dart';
import '../../../core/widgets/skeleton_widgets.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/dharma_sacred_term.dart';
import '../../../core/widgets/bilingual_text.dart';
import '../../root/controllers/root_controller.dart';
import '../controllers/sangha_controller.dart';
import 'support_chat_view.dart';
import 'connection_profile_view.dart';
import 'custom_chat_view.dart';
import 'institution_chat_view.dart';
import '../../consultation/views/consultation_room_view.dart';
import '../../consultation/bindings/consultation_binding.dart';
import '../../../data/services/realtime_communication_service.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/constants/dharma_roles.dart';
import '../../../core/utils/time_utils.dart';

class SanghaView extends GetView<SanghaController> {
  const SanghaView({super.key});

  static final RxBool _showSearch = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Obx(() {
          if (_showSearch.value) {
            return TextField(
              autofocus: true,
              onChanged: (val) => controller.searchQuery.value = val.trim(),
              decoration: InputDecoration(
                hintText: 'search_conversations_hint'.tr,
                hintStyle: DharmaTypography.body(fontSize: 15, color: AppColors.textTertiary),
                filled: true,
                fillColor: AppColors.searchBg,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.searchBar),
                  borderSide: BorderSide.none,
                ),
              ),
              style: DharmaTypography.body(fontSize: 15, color: AppColors.textPrimary),
            );
          }
          final title = controller.selectedTab.value == 0
              ? 'inbox'.tr
              : controller.selectedTab.value == 1
                  ? 'organisations'.tr
                  : 'consult'.tr;
          return Text(
            title,
            style: DharmaTypography.title(
              text: title,
              fontSize: 20,
              color: AppColors.governmentBlue,
            ),
          );
        }),
        backgroundColor: AppColors.cream,
        elevation: 0,
        foregroundColor: AppColors.governmentBlue,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: AppColors.border, height: 1.0),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppColors.governmentBlue),
          onPressed: () {
            try {
              Get.find<RootController>().openDrawer();
            } catch (_) {
              Scaffold.of(context).openDrawer();
            }
          },
        ),
        actions: [
          Obx(() => IconButton(
            icon: Icon(_showSearch.value ? Icons.close : Icons.search),
            onPressed: () {
              _showSearch.toggle();
              if (!_showSearch.value) {
                controller.searchQuery.value = '';
              }
            },
          )),
          Obx(() {
            if (controller.selectedTab.value == 2) {
              return IconButton(
                icon: const Icon(Icons.people_outline),
                onPressed: () {
                  final onlineUsers = RealtimeCommunicationService.to.presenceData.values
                      .map((e) => Map<String, dynamic>.from(e as Map))
                      .toList();
                  if (onlineUsers.isNotEmpty) _showOnlineSheet(onlineUsers);
                },
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: Column(
        children: [
          // tab selection
          _buildTabBar(),

          // role pills
          _buildRolePills(),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return ListView.builder(
                  itemCount: 6,
                  itemBuilder: (_, __) => const SkeletonListTile(),
                );
              }

              switch (controller.selectedTab.value) {
                case 0:
                  return _buildInboxTab();
                case 1:
                  return _buildOrganisationsTab();
                case 2:
                  return _buildConsultTab();
                default:
                  return _buildInboxTab();
              }
            }),
          ),
        ],
      ),
      floatingActionButton: _buildCopresenceFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildTabBar() {
    return Obx(() => SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _tabChip('inbox'.tr, 0),
          const SizedBox(width: 8),
          _tabChip('organisations'.tr, 1),
          const SizedBox(width: 8),
          _tabChip('consult'.tr, 2),
        ],
      ),
    ));
  }

  Widget _tabChip(String label, int index) {
    final isSelected = controller.selectedTab.value == index;
    return GestureDetector(
      onTap: () => controller.selectedTab.value = index,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.governmentBlue : AppColors.searchBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.governmentBlue : AppColors.border,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: DharmaTypography.small(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildInboxTab() {
    final pinned = controller.pinnedItems;
    final archived = controller.archivedItems;
    final locked = controller.lockedItems;
    final active = controller.activeItems;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        // Dharma Kendra Support
        _buildSanghaTile(controller.supportEntry, isSupport: true),

        // Pinned Section
        if (pinned.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Row(
              children: [
                Icon(Icons.push_pin, size: 14, color: AppColors.governmentBlue),
                const SizedBox(width: 6),
                Text(
                  'pinned'.tr.toTitleCase(),
                  style: DharmaTypography.caption(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          ...pinned.map((e) => _buildSanghaTile(e)),
        ],

        // Locked Section
        if (locked.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Row(
              children: [
                Icon(Icons.lock_outline, size: 14, color: AppColors.templeGold),
                const SizedBox(width: 6),
                Text(
                  'locked_chats'.tr.toTitleCase(),
                  style: DharmaTypography.caption(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          ...locked.map((e) => _buildSanghaTile(e)),
        ],

        // Active Chats Section
        if (active.isNotEmpty) ...[
          if (pinned.isNotEmpty || locked.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                children: [
                  Icon(Icons.chat_outlined, size: 14, color: AppColors.textTertiary),
                  const SizedBox(width: 6),
                  Text(
                    'chats'.tr.toTitleCase(),
                    style: DharmaTypography.caption(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textTertiary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ...active.map((e) => _buildSanghaTile(e)),
        ],

        // Archived Section
        if (archived.isNotEmpty)
          Obx(() {
            final isExpanded = controller.showArchived.value;
            return Column(
              children: [
                const Divider(height: 1, indent: 20, endIndent: 20),
                InkWell(
                  onTap: () => controller.showArchived.toggle(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Row(
                      children: [
                        Icon(
                          isExpanded ? Icons.archive : Icons.archive_outlined,
                          size: 20,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${'archived'.tr.toTitleCase()} (${archived.length})',
                          style: DharmaTypography.body(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          isExpanded ? Icons.expand_less : Icons.expand_more,
                          size: 20,
                          color: AppColors.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isExpanded)
                  ...archived.map((e) => _buildSanghaTile(e)),
              ],
            );
          }),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRolePills() {
    return Obx(() {
      // Role pills are active filters only on Buddies and Consult tabs
      if (controller.selectedTab.value != 2 && controller.selectedTab.value != 3) {
        return const SizedBox.shrink();
      }

      return SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          children: SanghaController.roles.map((role) {
            final isSelected = (role == 'All' && controller.selectedRole.value.isEmpty) ||
                controller.selectedRole.value == role;
            final localizedRoleLabel = _localizeRole(role);
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => controller.selectedRole.value = role == 'All' ? '' : role,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.templeGold.withOpacity(0.18) : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.templeGold : AppColors.border,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      localizedRoleLabel,
                      style: AppTheme.labelStyle.copyWith(
                        fontSize: 12,
                        color: isSelected ? AppColors.templeGold : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  String _localizeRole(String role) {
    switch (role.toLowerCase()) {
      case 'all':
        return 'all'.tr.toTitleCase();
      case 'seeker':
        return 'seeker'.tr.toTitleCase();
      case 'devotee':
        return 'devotee'.tr.toTitleCase();
      case 'scholar':
        return 'scholar'.tr.toTitleCase();
      case 'volunteer':
        return 'volunteer'.tr.toTitleCase();
      case 'priest':
        return 'priest'.tr.toTitleCase();
      case 'artist':
        return 'artist'.tr.toTitleCase();
      case 'musician':
        return 'musician'.tr.toTitleCase();
      case 'teacher':
        return 'teacher'.tr.toTitleCase();
      case 'astrologer':
        return 'Astrologer';
      case 'guide':
        return 'Guide';
      default:
        return role.toTitleCase();
    }
  }

  Widget _buildSanghaTile(Map<String, dynamic> entity, {bool isSupport = false}) {
    final isBuddy = entity['entity_type'] == 'buddy' || entity['entity_type'] == 'user';
    final isOfficial = entity['entity_type'] == 'official';
    final isConnectionRequest = entity['entity_type'] == 'connection_request';
    final isPending = entity['_is_pending'] == true;
    final isAccepted = entity['_is_accepted'] == true;

    final isInboxTab = controller.selectedTab.value == 0;

    final isPinned = controller.isPinned(entity);
    final isLocked = controller.isLocked(entity);
    final isBlocked = controller.isBlocked(entity);
    final isMuted = controller.isMuted(entity);
    final unreadCount = entity['unread_count'] as int? ?? 0;

    return DharmaCard(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.horizontalPadding,
        vertical: 4,
      ),
      padding: const EdgeInsets.all(14),
      onTap: () {
        if (isOfficial || isSupport) {
          Get.to(() => const SupportChatView());
        } else {
          _showBuddyProfile(entity);
        }
      },
      onLongPress: () => _showTileContextMenu(entity),
      child: Row(
        children: [
          Obx(() {
            final targetId = entity['entity_id']?.toString() ?? '';
            final isOnline = RealtimeCommunicationService.to.presenceData.containsKey(targetId);
            String? lastSeenStr;
            if (!isOnline && targetId.isNotEmpty) {
              try {
                final lastSeenMap = GetStorage().read<Map>('cached_last_seen');
                final lastSeenVal = lastSeenMap?[targetId] ?? entity['last_seen'];
                if (lastSeenVal != null && lastSeenVal.toString().isNotEmpty) {
                  final formatted = TimeUtils.formatChatTimestamp(lastSeenVal);
                  if (formatted.isNotEmpty) {
                    lastSeenStr = formatted;
                  }
                }
              } catch (_) {}
            }

            return Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: () {
                    if (isOfficial || isSupport) {
                      Get.to(() => ConnectionProfileView(entity: {
                        'entity_id': 'official_support',
                        'entity_type': 'official',
                        'name': 'Dharma Kendra Support',
                        'legal_name': 'Dharma Kendra Trust',
                        'founded_year': '09/09/2025',
                        'address': 'Sanatan Path, Rishikesh',
                        'website': 'dharmakendra.com',
                      }));
                    } else {
                      Get.to(() => ConnectionProfileView(entity: entity));
                    }
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isBlocked
                          ? AppColors.error.withOpacity(0.08)
                          : isLocked
                              ? AppColors.templeGold.withOpacity(0.1)
                              : (isPending
                                  ? Colors.orange.withOpacity(0.1)
                                  : (isAccepted
                                      ? const Color(0xFF198754).withOpacity(0.1)
                                      : (isOfficial
                                          ? AppColors.governmentBlue.withOpacity(0.1)
                                          : (isBuddy ? AppColors.libertyGreen.withOpacity(0.1) : AppColors.searchBg)))),
                      shape: BoxShape.circle,
                      image: (entity['avatar'] != null && entity['avatar'].toString().startsWith('http'))
                          ? DecorationImage(
                              image: NetworkImage(entity['avatar'].toString()),
                              fit: BoxFit.cover,
                            )
                          : (entity['imageUrl'] != null && entity['imageUrl'].toString().startsWith('http'))
                              ? DecorationImage(
                                  image: NetworkImage(entity['imageUrl'].toString()),
                                  fit: BoxFit.cover,
                                )
                              : null,
                    ),
                    child: (entity['avatar'] != null && entity['avatar'].toString().startsWith('http')) ||
                            (entity['imageUrl'] != null && entity['imageUrl'].toString().startsWith('http'))
                        ? null
                        : Icon(
                            isBlocked
                                ? Icons.block
                                : (isLocked
                                    ? Icons.lock
                                    : (isPending
                                        ? Icons.lock
                                        : (isAccepted
                                            ? Icons.check_circle
                                            : (isConnectionRequest
                                                ? Icons.person_add_alt_1
                                                : (isOfficial ? Icons.support_agent : _getIcon(entity['entity_type'])))))),
                            color: isBlocked
                                ? AppColors.error
                                : (isLocked
                                    ? AppColors.templeGold
                                    : (isPending
                                        ? Colors.orange
                                        : (isAccepted
                                            ? const Color(0xFF198754)
                                            : (isOfficial ? AppColors.governmentBlue : (isBuddy ? AppColors.libertyGreen : AppColors.governmentBlue))))),
                            size: 24,
                          ),
                  ),
                ),
                if (isOnline && !isOfficial)
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF198754),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  )
                else if (lastSeenStr != null && !isOfficial)
                  Positioned(
                    bottom: -4,
                    left: -4,
                    right: -4,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          lastSeenStr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (isPinned)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.governmentBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.push_pin, color: Colors.white, size: 10),
                    ),
                  ),
              ],
            );
          }),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entity['name'] ?? 'Connection',
                        style: DharmaTypography.body(
                          fontSize: 15,
                          fontWeight: isBlocked ? FontWeight.w400 : FontWeight.w500,
                          color: isBlocked ? AppColors.textTertiary : AppColors.textPrimary,
                          decoration: isBlocked ? TextDecoration.lineThrough : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isAccepted) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.check_circle, color: Color(0xFF198754), size: 14),
                    ],
                    if (isPending) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.lock, color: Colors.orange, size: 14),
                    ],
                    if (isOfficial) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, color: Colors.green, size: 16),
                    ] else if (entity['entity_type'] == 'temple' || entity['entity_type'] == 'institution' || entity['entity_type'] == 'organisation') ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified, color: AppColors.templeGold, size: 14),
                    ],
                    if (isMuted) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.volume_off, color: AppColors.textTertiary, size: 12),
                    ],
                    if (isLocked) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.lock, color: AppColors.templeGold, size: 12),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isBlocked
                    ? 'Blocked'
                    : (isInboxTab
                        ? (entity['latest_message'] ?? 'Start chatting')
                        : (isBuddy
                            ? (entity['mode'] ?? 'Pilgrim')
                            : (isAccepted
                                ? 'Connected \u00B7 ${entity['mode'] ?? 'Pilgrim'}'
                                : (isPending
                                    ? 'Request sent \u00B7 Awaiting acceptance'
                                    : entity['latest_message'] ?? '')))),
                  style: DharmaTypography.caption(
                    fontSize: 13,
                    color: isBlocked ? AppColors.textTertiary.withOpacity(0.5) : AppColors.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.governmentBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : unreadCount.toString(),
                style: DharmaTypography.caption(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            )
          else if (isBuddy) ...[
            // no trailing widget
          ] else if (isAccepted) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF198754).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Connected',
                style: DharmaTypography.caption(fontSize: 10, color: const Color(0xFF198754), fontWeight: FontWeight.bold),
              ),
            ),
          ] else if (isPending) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Pending',
                style: DharmaTypography.caption(fontSize: 10, color: Colors.orange, fontWeight: FontWeight.bold),
              ),
            ),
          ] else ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  TimeUtils.formatChatTimestamp(entity['time_ago'] ?? entity['timestamp']),
                  style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
                ),
                if (unreadCount > 0)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.governmentBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  void _showTileContextMenu(Map<String, dynamic> entity) {
    final entityId = controller.entityId(entity);
    final isPinned = controller.isPinned(entity);
    final isArchived = controller.isArchived(entity);
    final isLocked = controller.isLocked(entity);
    final isBlocked = controller.isBlocked(entity);
    final isMuted = controller.isMuted(entity);

    HapticFeedback.mediumImpact();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxxxl)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              entity['name'] ?? 'Options',
              style: DharmaTypography.h3(
                text: entity['name'] ?? 'Options',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _contextTile(
              icon: isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              label: isPinned ? 'Unpin' : 'Pin',
              color: AppColors.governmentBlue,
              onTap: () { Get.back(); controller.togglePin(entityId); },
            ),
            _contextTile(
              icon: isArchived ? Icons.unarchive : Icons.archive_outlined,
              label: isArchived ? 'Unarchive' : 'Archive',
              color: AppColors.heritageBrownLight,
              onTap: () { Get.back(); controller.toggleArchive(entityId); },
            ),
            _contextTile(
              icon: isLocked ? Icons.lock_open : Icons.lock_outline,
              label: isLocked ? 'Unlock' : 'Lock',
              color: AppColors.templeGold,
              onTap: () { Get.back(); controller.toggleLock(entityId); },
            ),
            _contextTile(
              icon: isMuted ? Icons.volume_up : Icons.volume_off_outlined,
              label: isMuted ? 'Unmute' : 'Mute',
              color: AppColors.textSecondary,
              onTap: () { Get.back(); controller.toggleMute(entityId); },
            ),
            if (isBlocked)
              _contextTile(
                icon: Icons.person_add_outlined,
                label: 'Unblock',
                color: AppColors.success,
                onTap: () { Get.back(); controller.unblockEntity(entityId); },
              )
            else
              _contextTile(
                icon: Icons.block_outlined,
                label: 'Block',
                color: AppColors.error,
                onTap: () {
                  Get.back();
                  Get.defaultDialog(
                    title: 'Block User',
                    middleText: 'Are you sure you want to block ${entity['name'] ?? 'this user'}?',
                    textConfirm: 'Block',
                    confirmTextColor: Colors.white,
                    onConfirm: () {
                      Get.back();
                      controller.blockEntity(entityId);
                    },
                  );
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _contextTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        label,
        style: DharmaTypography.body(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      minLeadingWidth: 32,
    );
  }

  void _showBuddyProfile(Map<String, dynamic> entity) {
    final isOrg = controller.isOrgEntity(entity);
    final isConsult = controller.isConsultantEntity(entity);

    if (isOrg) {
      final orgId = (entity['entity_id'] ?? entity['id'] ?? '').toString();
      final name = (entity['name'] ?? 'Institution').toString();
      Get.to(() => InstitutionChatView(
        institutionId: orgId,
        name: name,
      ));
    } else if (isConsult) {
      final consultId = (entity['entity_id'] ?? entity['id'] ?? '').toString();
      final name = (entity['name'] ?? 'Consultant').toString();
      final specialty = (entity['specialty'] ?? entity['category'] ?? 'Vedic Guidance').toString();
      Get.to(
        () => const ConsultationRoomView(),
        binding: ConsultationBinding(),
        arguments: {
          'providerId': consultId,
          'providerName': name,
          'consultantType': specialty,
          'title': '$name Consultation',
        },
      );
    } else {
      Get.to(() => CustomChatView(entity: entity));
    }
  }

  void _showOnlineSheet(List<Map<String, dynamic>> onlineUsers) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxxxl)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Online in ',
                      style: DharmaTypography.title(fontSize: 18, color: AppColors.textPrimary),
                    ),
                    DharmaSacredTerm.sangha(layout: DharmaSacredTermLayout.inline),
                    Text(
                      ' (${onlineUsers.length})',
                      style: DharmaTypography.title(fontSize: 18, color: AppColors.textPrimary),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: Get.height * 0.4),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: onlineUsers.length,
                itemBuilder: (context, index) {
                  final user = onlineUsers[index];
                  final name = user['name'] ?? 'Dharma Seeker';
                  final mode = user['mode'] ?? 'Pilgrim';
                  return ListTile(
                    leading: _buildShapeAvatar(name, mode, 36),
                    title: Text(name, style: DharmaTypography.body(fontSize: 15, fontWeight: FontWeight.w500)),
                    subtitle: Text(mode, style: DharmaTypography.caption(fontSize: 13, color: AppColors.textTertiary)),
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

  IconData _getIcon(String? type) {
    switch (type) {
      case 'temple':
      case 'institution':
      case 'organisation':
        return Icons.temple_hindu;
      case 'teacher': return Icons.person;
      case 'buddy': return Icons.person_pin;
      default: return Icons.group;
    }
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
          border: Border.all(color: Colors.white, width: 2),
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
              border: Border.all(color: Colors.white, width: 2),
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
          border: Border.all(color: Colors.white, width: 2),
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
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: textChild,
      );
    }
  }

  Widget? _buildCopresenceFAB() {
    return Obx(() {
      if (controller.selectedTab.value != 2) return const SizedBox.shrink();

      final onlineUsers = RealtimeCommunicationService.to.presenceData.values
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (onlineUsers.isEmpty) return const SizedBox.shrink();

      const limit = 3;
      final displayUsers = onlineUsers.take(limit).toList();
      final extraCount = onlineUsers.length - limit;

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _showOnlineSheet(onlineUsers),
          backgroundColor: AppColors.governmentBlue,
          elevation: 6,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.circle, color: Color(0xFF198754), size: 10),
              const SizedBox(width: 8),
              Text(
                '${onlineUsers.length} Online',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 30,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < displayUsers.length; i++)
                      Align(
                        widthFactor: 0.65,
                        child: _buildShapeAvatar(
                          displayUsers[i]['name'] ?? 'Seeker',
                          displayUsers[i]['mode'] ?? 'Pilgrim',
                          26,
                        ),
                      ),
                    if (extraCount > 0)
                      Align(
                        widthFactor: 0.65,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade800,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Center(
                            child: Text(
                              '+$extraCount',
                              style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildOrganisationsTab() {
    return Obx(() {
      final list = controller.orgInboxItems;
      final query = controller.searchQuery.value.toLowerCase();
      final filtered = list.where((org) {
        final name = (org['name'] ?? '').toString().toLowerCase();
        return query.isEmpty || name.contains(query);
      }).toList();

      if (filtered.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.temple_hindu_outlined, size: 48, color: AppColors.textTertiary),
              const SizedBox(height: 12),
              Text(
                'no_institutions_followed'.tr.isNotEmpty && 'no_institutions_followed'.tr != 'no_institutions_followed'
                    ? 'no_institutions_followed'.tr
                    : 'No institutions followed yet',
                style: DharmaTypography.body(fontSize: 15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              Text(
                'Follow temples and spiritual centres to see them here',
                style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
              ),
            ],
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: filtered.map((e) => _buildSanghaTile(e)).toList(),
      );
    });
  }

  Widget _buildConsultTab() {
    return Obx(() {
      final selectedRoleFilter = controller.selectedRole.value.toLowerCase();
      final query = controller.searchQuery.value.toLowerCase();

      final list = controller.dharmaUsers.where((u) {
        final isConsultant = u.roles.any((r) => DharmaRoles.isConsultant(r)) ||
            (u.specialty.isNotEmpty && DharmaRoles.isConsultant(u.specialty));

        if (!isConsultant) return false;

        // Apply role filter if active
        if (selectedRoleFilter.isNotEmpty && selectedRoleFilter != 'all') {
          final matchesRole = u.roles.any((r) => r.toLowerCase() == selectedRoleFilter) ||
              u.specialty.toLowerCase().contains(selectedRoleFilter);
          if (!matchesRole) return false;
        }

        // Apply search query
        if (query.isNotEmpty && !u.name.toLowerCase().contains(query)) {
          return false;
        }

        return true;
      }).toList();

      if (list.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.psychology_outlined, size: 48, color: AppColors.textTertiary),
              const SizedBox(height: 12),
              Text('No consultants found', style: DharmaTypography.body(fontSize: 15, color: AppColors.textSecondary)),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final consult = list[index];
          final specialtyText = consult.specialty.isNotEmpty ? consult.specialty : (consult.roles.isNotEmpty ? consult.roles.first.toTitleCase() : 'Consultant');

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.templeGold.withOpacity(0.12),
              radius: 24,
              child: Icon(Icons.psychology, color: AppColors.templeGold, size: 24),
            ),
            title: Text(
              consult.name,
              style: DharmaTypography.title(text: consult.name, fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.templeGold.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      specialtyText,
                      style: DharmaTypography.caption(fontSize: 11, color: AppColors.templeGold, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, size: 12, color: AppColors.templeGold),
                      Text(' ${consult.rating}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: consult.availability == 'Available' ? const Color(0xFF198754).withOpacity(0.1) : AppColors.searchBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                consult.availability,
                style: TextStyle(
                  fontSize: 11,
                  color: consult.availability == 'Available' ? const Color(0xFF198754) : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onTap: () {
              // Open structured ConsultationRoomView for consultants
              Get.to(
                () => const ConsultationRoomView(),
                binding: ConsultationBinding(),
                arguments: {
                  'providerId': consult.id,
                  'providerName': consult.name,
                  'consultantType': specialtyText,
                  'title': '${consult.name} Consultation',
                },
              );
            },
          );
        },
      );
    });
  }
}
