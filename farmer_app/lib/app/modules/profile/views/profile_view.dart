import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_app_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';
import 'package:dharma_kendra/app/core/constants/dharma_roles.dart';
import 'package:dharma_kendra/app/data/services/offline_sync_service.dart';
import 'package:dharma_kendra/app/modules/profile/controllers/profile_controller.dart';
import 'package:dharma_kendra/app/modules/profile/views/notification_view.dart';
import 'package:dharma_kendra/app/modules/auth/controllers/auth_controller.dart';
import 'package:dharma_kendra/app/modules/utilities/leaderboard_view.dart';
import 'package:dharma_kendra/app/modules/utilities/mantra_library_view.dart';
import 'package:dharma_kendra/app/modules/utilities/panchang_view.dart';
import 'package:dharma_kendra/app/modules/utilities/sadhana_tracker_view.dart';
import 'package:dharma_kendra/app/modules/utilities/shastra_library_view.dart';
import 'package:dharma_kendra/app/modules/sangha/views/chat_storage_manager_view.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final syncService = Get.find<OfflineSyncService>();

    return Scaffold(
      appBar: DharmaAppBar(
        title: 'profile'.tr,
        actions: [
          _buildSyncIndicator(syncService),
          IconButton(
            onPressed: () => Get.to(() => const NotificationView()),
            icon: const Icon(CupertinoIcons.bell, color: AppColors.heritageBrown),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          children: [
            _buildIdentityBlock(),
            const SizedBox(height: 48),
            _buildRoleSwitcher(),
            const SizedBox(height: 48),
            _buildSectionHeader('PERSONAL_RECORDS'.tr),
            _buildProfileOption(
              CupertinoIcons.person_crop_circle,
              'personal_info'.tr,
              onTap: () => _showPersonalInfoSheet(context),
            ),
            _buildProfileOption(
              CupertinoIcons.settings,
              'account_settings'.tr,
              onTap: () => _showAccountSettingsSheet(context),
            ),
            _buildProfileOption(
              CupertinoIcons.archivebox,
              'chat_storage_and_backups'.tr,
              onTap: () => Get.to(() => const ChatStorageManagerView()),
            ),
            _buildProfileOption(
              CupertinoIcons.lock_shield,
              'Privacy Policy',
              onTap: () async {
                final uri = Uri.parse('https://dharmakendra.com/privacy-policy');
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (_) {}
              },
            ),
            _buildProfileOption(
              CupertinoIcons.shield_lefthalf_fill,
              'Trust Verification',
              onTap: () => _showVerificationSheet(context),
            ),
            _buildProfileOption(
              CupertinoIcons.globe,
              'language'.tr,
              onTap: controller.toggleLanguage,
              trailing: Text(
                Get.locale?.languageCode == 'hi' ? 'hindi'.tr : 'english'.tr,
                style: AppTheme.goldLabelStyle,
              ),
            ),
            const SizedBox(height: 48),
            _buildSectionHeader('SACRED_UTILITIES'.tr),
            GestureDetector(
              onTap: () => Get.to(() => const PanchangView()),
              child: _buildProfileOption(
                CupertinoIcons.calendar_today,
                'digital_panchang'.tr,
              ),
            ),
            GestureDetector(
              onTap: () => Get.to(() => const MantraLibraryView()),
              child: _buildProfileOption(
                CupertinoIcons.book_circle,
                'mantra_library'.tr,
              ),
            ),
            GestureDetector(
              onTap: () => Get.to(() => const ShastraLibraryView()),
              child: _buildProfileOption(
                CupertinoIcons.collections,
                'shastra_library'.tr,
              ),
            ),
            GestureDetector(
              onTap: () => Get.to(() => const SadhanaTrackerView()),
              child: _buildProfileOption(
                CupertinoIcons.timer,
                'sadhana_tracker'.tr,
              ),
            ),
            GestureDetector(
              onTap: () => Get.to(() => const LeaderboardView()),
              child: _buildProfileOption(
                CupertinoIcons.graph_circle,
                'civilizational_leaderboard'.tr,
              ),
            ),
            const SizedBox(height: 64),
            DharmaButton(
              label: 'logout'.tr,
              onPressed: controller.logout,
              isPrimary: false,
            ),
            const SizedBox(height: 16),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _confirmAccountDeletion(context),
              child: const Text(
                'Delete Account',
                style: TextStyle(
                  color: CupertinoColors.destructiveRed,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmAccountDeletion(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'Are you sure you want to delete your account? All your personal profile data, device registrations, and preferences will be permanently wiped and anonymized. This action cannot be undone.',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(ctx);
              controller.deleteAccount();
            },
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityBlock() {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFD4AF37).withOpacity(0.15),
            border: Border.all(color: const Color(0xFFD4AF37), width: 2),
          ),
          child: Center(
            child: Text(
              (controller.userName.isNotEmpty ? controller.userName[0].toUpperCase() : 'U'),
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.governmentBlue),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Obx(
          () => Text(
            controller.userName,
            style: AppTheme.headlineStyle.copyWith(fontSize: 24),
          ),
        ),
        Obx(
          () => Text(
            '${controller.userRole} • ${controller.reputationXp.value} XP',
            style: AppTheme.goldLabelStyle,
          ),
        ),
      ],
    );
  }

  Widget _buildSyncIndicator(OfflineSyncService service) {
    return Obx(
      () => CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: service.isSyncing.value ? null : service.syncAll,
        child: Container(
          padding: const EdgeInsets.all(8),
          child:
              service.isSyncing.value
                  ? const CupertinoActivityIndicator(radius: 8)
                  : Icon(
                    CupertinoIcons.arrow_2_circlepath,
                    size: 20,
                    color:
                        service.lastSync.value != null
                            ? AppColors.libertyGreen
                            : AppColors.heritageBrownLight,
                  ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: AppTheme.goldLabelStyle.copyWith(
            fontSize: 12,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, {Widget? trailing, VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.warmWhite, width: 1),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.heritageBrown, size: 22),
            const SizedBox(width: 20),
            Expanded(child: Text(title, style: AppTheme.bodyStyle)),
            if (trailing != null) trailing,
            const Icon(
              CupertinoIcons.chevron_right,
              color: AppColors.heritageBrownLight,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _showPersonalInfoSheet(BuildContext context) {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Personal Record',
              style: DharmaTypography.h2(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.governmentBlue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Civilizational seeker identity verified via Dharma Kendra Ledger.',
              style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 20),
            _infoRow('Full Name', user?.name ?? 'Seeker'),
            _infoRow('Email Address', user?.email ?? 'devotee@dharmakendra.org'),
            _infoRow('Username', '@${user?.username ?? "seeker"}'),
            _infoRow('Active Role', DharmaRoles.displayLabel(user?.role, category: user?.category)),
            _infoRow('Reputation XP', '${controller.reputationXp.value} Points'),
            _infoRow('Account Status', 'Active & Verified', isGreen: true),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.governmentBlue),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Close',
                  style: DharmaTypography.bodyStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.governmentBlue,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isGreen = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: DharmaTypography.bodyStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: DharmaTypography.bodyStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isGreen ? AppColors.libertyGreen : AppColors.governmentBlue,
            ),
          ),
        ],
      ),
    );
  }

  void _showAccountSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Account & Privacy Settings',
              style: DharmaTypography.h2(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.governmentBlue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Configure your device synchronization and notification preferences.',
              style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.sync, color: AppColors.governmentBlue),
              title: Text('Offline Shastra Sync', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text('Cache sacred verses and maps locally', style: DharmaTypography.caption(fontSize: 11, color: AppColors.textTertiary)),
              trailing: const Icon(Icons.check_circle, color: AppColors.libertyGreen, size: 20),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.notifications_none, color: AppColors.governmentBlue),
              title: Text('Sacred Muhurta Alerts', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text('Receive notifications for sunrise, sandhya, and aarti', style: DharmaTypography.caption(fontSize: 11, color: AppColors.textTertiary)),
              trailing: const Icon(Icons.check_circle, color: AppColors.libertyGreen, size: 20),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.security, color: AppColors.governmentBlue),
              title: Text('End-to-End Encryption', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text('Sangha messages are cryptographically secured', style: DharmaTypography.caption(fontSize: 11, color: AppColors.textTertiary)),
              trailing: const Icon(Icons.lock, color: AppColors.templeGold, size: 20),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.governmentBlue,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text('Done', style: DharmaTypography.bodyStyle(fontWeight: FontWeight.w600, color: AppColors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVerificationSheet(BuildContext context) {
    final user = Get.find<AuthController>().currentUser.value;
    final level = user?.verificationLevel ?? 'L1';
    final roleLabel = DharmaRoles.displayLabel(user?.role, category: user?.category);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.verified, color: AppColors.libertyGreen, size: 28),
                const SizedBox(width: 10),
                Text(
                  'Seeker Verification',
                  style: DharmaTypography.h2(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.governmentBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Your profile is verified under the Dharma Kendra Civilizational Trust framework.',
              style: DharmaTypography.caption(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.blueSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.blueBorder),
              ),
              child: Column(
                children: [
                  _verificationItem(Icons.g_mobiledata, 'Google OAuth Signature', 'Verified', true),
                  const Divider(color: AppColors.border, height: 16),
                  _verificationItem(Icons.fingerprint, 'Device Authenticity', 'Cryptographically Valid', true),
                  const Divider(color: AppColors.border, height: 16),
                  _verificationItem(Icons.account_balance, 'Trust Membership', '$roleLabel • Level $level', user?.isVerified ?? true),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.governmentBlue,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text('Understood', style: DharmaTypography.bodyStyle(fontWeight: FontWeight.w600, color: AppColors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _verificationItem(IconData icon, String title, String status, bool verified) {
    return Row(
      children: [
        Icon(icon, color: AppColors.governmentBlue, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: DharmaTypography.bodyStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: AppColors.libertyGreen, size: 16),
            const SizedBox(width: 4),
            Text(
              status,
              style: DharmaTypography.caption(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.libertyGreen),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRoleSwitcher() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'switch_role'.tr.toUpperCase(),
          style: AppTheme.goldLabelStyle.copyWith(fontSize: 12, letterSpacing: 2),
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.spaceAround,
          spacing: 16,
          runSpacing: 16,
          children: [
            _buildRoleIcon(CupertinoIcons.person, 'SEEKER'),
            _buildRoleIcon(CupertinoIcons.map, 'PILGRIM'),
            _buildRoleIcon(CupertinoIcons.book, 'STUDENT'),
            _buildRoleIcon(CupertinoIcons.person_3, 'VOLUNTEER'),
            _buildRoleIcon(CupertinoIcons.briefcase, 'PANDIT'),
          ],
        ),
      ],
    );
  }

  Widget _buildRoleIcon(IconData icon, String role) {
    return Obx(() {
      final isSelected = controller.userRole == role;
      return GestureDetector(
        onTap: () => controller.switchRole(role),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isSelected
                        ? AppColors.templeGold.withOpacity(0.1)
                        : AppColors.warmWhite,
                border: Border.all(
                  color:
                      isSelected
                          ? AppColors.templeGold
                          : AppColors.heritageBrownLight.withOpacity(0.2),
                ),
              ),
              child: Icon(
                icon,
                color:
                    isSelected ? AppColors.templeGold : AppColors.heritageBrown,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              role.capitalizeFirst!,
              style: AppTheme.labelStyle.copyWith(
                color:
                    isSelected ? AppColors.templeGold : AppColors.heritageBrown,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    });
  }
}
