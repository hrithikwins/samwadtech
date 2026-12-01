import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/profile/controllers/profile_controller.dart';
import '../../modules/profile/views/profile_view.dart';
import '../../modules/sangha/views/support_chat_view.dart';
import 'language_selection_sheet.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final profile = Get.find<ProfileController>();

    return Drawer(
      child: SafeArea(
        child: Obx(
          () => Column(
            children: [
              _buildUserHeader(auth, profile),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildSection('SETTINGS'),
                    _buildDrawerItem(
                      Icons.settings_outlined,
                      'Settings',
                      () => Get.to(() => const ProfileView()),
                    ),
                    _buildDrawerItem(
                      Icons.language_outlined,
                      'Language',
                      () => Get.bottomSheet(
                        const LanguageSelectionSheet(),
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                    _buildSection('SUPPORT & TRUST'),
                    _buildDrawerItem(
                      Icons.feedback_outlined,
                      'Feedback',
                      () => _showFeedbackSheet(context),
                    ),
                    _buildDrawerItem(
                      Icons.info_outline,
                      'About Darshan',
                      () => _showAboutDialog(context),
                    ),
                  ],
                ),
              ),
              _buildLogout(auth),
            ],
          ),
        ),
      ),
    );
  }

  void _showFeedbackSheet(BuildContext context) {
    int rating = 5;
    String selectedCategory = 'General';
    final feedbackController = TextEditingController();
    final categories = [
      'General',
      'App Experience',
      'Sacred Content',
      'Report an Issue',
      'Preservation Suggestion'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: EdgeInsets.only(
            top: 24,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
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
                  'Devotee Feedback & Suggestions',
                  style: DharmaTypography.h2(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.governmentBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your reflections guide our sacred preservation mission.',
                  style: DharmaTypography.caption(
                    fontSize: 13,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  DharmaTypography.formatFolio('EXPERIENCE RATING'),
                  style: DharmaTypography.mono(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starIndex = index + 1;
                    return IconButton(
                      onPressed: () {
                        setSheetState(() => rating = starIndex);
                      },
                      icon: Icon(
                        starIndex <= rating ? Icons.star : Icons.star_border,
                        color: AppColors.templeGold,
                        size: 32,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Text(
                  DharmaTypography.formatFolio('CATEGORY'),
                  style: DharmaTypography.mono(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((cat) {
                    final isSelected = selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: AppColors.governmentBlue,
                      backgroundColor: AppColors.blueSurface,
                      labelStyle: DharmaTypography.caption(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected ? AppColors.white : AppColors.textSecondary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.governmentBlue
                              : AppColors.blueBorder,
                        ),
                      ),
                      onSelected: (val) {
                        if (val) setSheetState(() => selectedCategory = cat);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  DharmaTypography.formatFolio('YOUR REFLECTION'),
                  style: DharmaTypography.mono(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: feedbackController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Share your thoughts, sacred corrections, or suggestions...',
                    hintStyle: DharmaTypography.caption(fontSize: 13, color: AppColors.textDisabled),
                    filled: true,
                    fillColor: AppColors.blueSurface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.blueBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.blueBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.governmentBlue, width: 1.5),
                    ),
                  ),
                  style: DharmaTypography.bodyStyle(fontSize: 14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.governmentBlue,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      Get.snackbar(
                        'Feedback Received',
                        'Thank you for contributing to the sacred preservation of Bharat.',
                        backgroundColor: AppColors.governmentBlue,
                        colorText: AppColors.white,
                        snackPosition: SnackPosition.BOTTOM,
                        margin: const EdgeInsets.all(16),
                      );
                    },
                    child: Text(
                      'Submit Feedback',
                      style: DharmaTypography.bodyStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Get.to(() => const SupportChatView());
                    },
                    icon: const Icon(Icons.forum_outlined, size: 18, color: AppColors.governmentBlue),
                    label: Text(
                      'Need immediate assistance? Open Support Chat',
                      style: DharmaTypography.caption(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.governmentBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.blueSurface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.templeGold.withOpacity(0.3)),
              ),
              child: Image.asset(
                'lib/images/logo.webp',
                height: 48,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Darshan',
              style: DharmaTypography.h1(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.governmentBlue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'A Civilizational Trust for Bharat',
              style: DharmaTypography.bodyStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.heritageBrown,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.blueLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Version 1.0.0 (Build 1)',
                style: DharmaTypography.mono(
                  fontSize: 11,
                  color: AppColors.governmentBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Dedicated to the digital preservation, sacred architecture, and living wisdom traditions of Bharat. Built with civilizational trust, open records, and devotion.',
              textAlign: TextAlign.center,
              style: DharmaTypography.caption(
                fontSize: 12,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () async {
                    final uri = Uri.parse('https://dharmakendra.org');
                    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                  child: Text(
                    'Website',
                    style: DharmaTypography.bodyStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.governmentBlue,
                    ),
                  ),
                ),
                Text('·', style: DharmaTypography.caption(color: AppColors.textTertiary)),
                TextButton(
                  onPressed: () async {
                    final uri = Uri.parse('https://dharmakendra.org/privacy');
                    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                  child: Text(
                    'Privacy',
                    style: DharmaTypography.bodyStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.governmentBlue,
                    ),
                  ),
                ),
                Text('·', style: DharmaTypography.caption(color: AppColors.textTertiary)),
                TextButton(
                  onPressed: () async {
                    final uri = Uri.parse('https://dharmakendra.org/terms');
                    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                  child: Text(
                    'Terms',
                    style: DharmaTypography.bodyStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.governmentBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '© 2026 Dharma Kendra Trust · All Rights Reserved',
              style: DharmaTypography.caption(fontSize: 10, color: AppColors.textDisabled),
            ),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Close',
                style: DharmaTypography.bodyStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.governmentBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserHeader(AuthController auth, ProfileController profile) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      decoration: BoxDecoration(
        color: AppColors.governmentBlue.withOpacity(0.05),
        border: Border(
          bottom: BorderSide(
            color: AppColors.heritageBrownLight.withOpacity(0.1),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Image.asset(
              'lib/images/logo.webp',
              height: 40,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 12),
          CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.templeGold.withOpacity(0.2),
            child: Text(
              (auth.currentUser.value?.name ?? 'U')
                  .substring(0, 1)
                  .toUpperCase(),
              style: AppTheme.headlineStyle.copyWith(fontSize: 24),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            auth.currentUser.value?.name ?? 'Universal Seeker',
            style: AppTheme.subheadingStyle,
          ),
          const SizedBox(height: 4),
          Text(
            '${auth.currentUser.value?.role ?? 'SEEKER'} · ${profile.reputationXp.value} XP',
            style: AppTheme.goldLabelStyle.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Text(
        title,
        style: AppTheme.goldLabelStyle.copyWith(
          fontSize: 11,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.heritageBrown, size: 22),
      title: Text(title, style: AppTheme.bodyStyle.copyWith(fontSize: 15)),
      trailing: const Icon(
        Icons.chevron_right,
        size: 18,
        color: AppColors.heritageBrownLight,
      ),
      dense: true,
      onTap: () {
        Navigator.pop(Get.context!);
        onTap();
      },
    );
  }

  Widget _buildLogout(AuthController auth) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.heritageBrownLight.withOpacity(0.1),
          ),
        ),
      ),
      child: ListTile(
        leading: const Icon(Icons.logout, color: Colors.red, size: 22),
        title: Text(
          'logout'.tr,
          style: AppTheme.bodyStyle.copyWith(
            fontSize: 15,
            color: Colors.red,
          ),
        ),
        onTap: () async {
          Navigator.pop(Get.context!);
          final confirm = await Get.dialog<bool>(
            AlertDialog(
              title: Text('logout'.tr),
              content: Text('logout_confirm'.tr),
              actions: [
                TextButton(
                  onPressed: () => Get.back(result: false),
                  child: Text('cancel'.tr),
                ),
                TextButton(
                  onPressed: () => Get.back(result: true),
                  child: Text('logout'.tr),
                ),
              ],
            ),
          );
          if (confirm == true) {
            auth.logout();
          }
        },
      ),
    );
  }
}
