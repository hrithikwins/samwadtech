import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/constants/charcha_roles.dart';
import '../controllers/charcha_controller.dart';

class ModToolsView extends StatefulWidget {
  const ModToolsView({super.key});

  @override
  State<ModToolsView> createState() => _ModToolsViewState();
}

class _ModToolsViewState extends State<ModToolsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final controller = CharchaController.to;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final comm = controller.selectedCommunity.value;
    if (comm != null) {
      controller.fetchPendingGuests(comm.id);
      controller.fetchCommunityMembers(comm.id);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final community = controller.selectedCommunity.value;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.governmentBlue),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shield, color: AppColors.primaryOrange, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Mod Tools',
                  style: DharmaTypography.title(
                    fontWeight: FontWeight.w700,
                    color: AppColors.governmentBlue,
                  ),
                ),
              ],
            ),
            Text(
              community?.name ?? 'Community',
              style: DharmaTypography.caption(
                color: AppColors.neutral600,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.governmentBlue,
          unselectedLabelColor: AppColors.neutral500,
          indicatorColor: AppColors.primaryOrange,
          indicatorWeight: 3,
          tabs: [
            Obx(() => Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Verification Queue'),
                      if (controller.pendingGuests.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryRed,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${controller.pendingGuests.length}',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                )),
            const Tab(text: 'Members & Roles'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildVerificationQueueTab(context),
          _buildMembersTab(context),
        ],
      ),
    );
  }

  Widget _buildVerificationQueueTab(BuildContext context) {
    return Obx(() {
      final guests = controller.pendingGuests;

      if (guests.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 64, color: Colors.green.shade400),
              const SizedBox(height: 16),
              Text(
                'Verification Queue Empty',
                style: DharmaTypography.h3(color: AppColors.neutral800),
              ),
              const SizedBox(height: 6),
              Text(
                'No guests currently waiting for voice verification.',
                style: DharmaTypography.caption(color: AppColors.neutral500),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: guests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, index) {
          final guest = guests[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.neutral100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.neutral300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primaryOrange.withOpacity(0.2),
                      child: Text(
                        guest.name.isNotEmpty ? guest.name[0].toUpperCase() : '?',
                        style: const TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            guest.name,
                            style: DharmaTypography.body(
                              fontWeight: FontWeight.w700,
                              color: AppColors.neutral900,
                            ),
                          ),
                          Text(
                            '@${guest.username}',
                            style: DharmaTypography.caption(
                              color: AppColors.neutral500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Waiting in VC',
                        style: TextStyle(color: Colors.amber.shade900, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Get.defaultDialog(
                            title: 'Reject Verification?',
                            middleText: 'Do you want to dismiss ${guest.name}\'s verification request?',
                            textConfirm: 'Reject',
                            textCancel: 'Cancel',
                            confirmTextColor: Colors.white,
                            buttonColor: AppColors.primaryRed,
                            onConfirm: () {
                              controller.pendingGuests.removeWhere((g) => g.userId == guest.userId);
                              Get.back();
                            },
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.neutral700,
                          side: const BorderSide(color: AppColors.neutral300),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Dismiss'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.verified, size: 16),
                        label: const Text('Approve as Member'),
                        onPressed: () => controller.approveGuest(guest.userId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildMembersTab(BuildContext context) {
    return Obx(() {
      final members = controller.communityMembers;

      if (members.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: members.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (ctx, index) {
          final member = members[index];
          final isMod = member.isMod || member.isAdmin;

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
            leading: CircleAvatar(
              backgroundColor: isMod ? AppColors.primaryOrange.withOpacity(0.2) : AppColors.governmentBlue.withOpacity(0.1),
              child: Text(
                member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: isMod ? AppColors.primaryOrange : AppColors.governmentBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              member.name,
              style: DharmaTypography.body(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '@${member.username} · Joined ${member.joinedAt != null ? _formatDate(member.joinedAt!) : ""}',
              style: DharmaTypography.caption(fontSize: 11),
            ),
            trailing: PopupMenuButton<String>(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isMod ? AppColors.primaryOrange.withOpacity(0.12) : AppColors.neutral200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      CharchaRoles.displayLabel(member.role),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isMod ? AppColors.primaryOrange : AppColors.neutral800,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down, size: 16),
                  ],
                ),
              ),
              onSelected: (action) {
                if (action == 'make_mod') {
                  controller.updateMemberRole(member.userId, CharchaRoles.mod);
                } else if (action == 'make_member') {
                  controller.updateMemberRole(member.userId, CharchaRoles.member);
                }
              },
              itemBuilder: (ctx) => [
                if (!member.isMod && !member.isAdmin)
                  const PopupMenuItem(
                    value: 'make_mod',
                    child: Text('Promote to Moderator 🛡'),
                  ),
                if (member.isMod)
                  const PopupMenuItem(
                    value: 'make_member',
                    child: Text('Demote to Member'),
                  ),
              ],
            ),
          );
        },
      );
    });
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
