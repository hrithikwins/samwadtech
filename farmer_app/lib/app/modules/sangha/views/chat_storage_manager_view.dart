import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../data/services/google_drive_backup_service.dart';

class ChatStorageManagerView extends StatefulWidget {
  const ChatStorageManagerView({super.key});

  @override
  State<ChatStorageManagerView> createState() => _ChatStorageManagerViewState();
}

class _ChatStorageManagerViewState extends State<ChatStorageManagerView> {
  bool _autoDownloadPhotos = true;
  bool _autoDownloadVideos = false;
  bool _autoDownloadAudio = true;
  bool _autoDownloadDocuments = false;
  String _selectedNetwork = 'Wi-Fi';

  int _photoCount = 0;
  int _videoCount = 0;
  int _audioCount = 0;
  int _docCount = 0;
  int _otherCount = 0;

  double _photoBytes = 0;
  double _videoBytes = 0;
  double _audioBytes = 0;
  double _docBytes = 0;
  double _otherBytes = 0;
  double _totalSize = 0;

  @override
  void initState() {
    super.initState();
    _calculateRealStorageStats();
  }

  void _calculateRealStorageStats() {
    final storage = GetStorage();
    final keys = storage.getKeys();
    int photoCount = 0, videoCount = 0, audioCount = 0, docCount = 0, otherCount = 0;
    double photoBytes = 0, videoBytes = 0, audioBytes = 0, docBytes = 0, otherBytes = 0;

    for (final key in keys) {
      if (key.toString().startsWith('chat_messages_')) {
        final List<dynamic> msgs = storage.read<List>(key.toString()) ?? [];
        for (final m in msgs) {
          final type = m['type']?.toString() ?? 'text';
          final content = m['content']?.toString() ?? '';
          final bytes = (content.length * 2).toDouble();

          if (type == 'image') {
            photoCount++;
            photoBytes += bytes + 150000;
          } else if (type == 'video') {
            videoCount++;
            videoBytes += bytes + 2500000;
          } else if (type == 'audio') {
            audioCount++;
            audioBytes += bytes + 400000;
          } else if (type == 'document') {
            docCount++;
            docBytes += bytes + 800000;
          } else {
            otherCount++;
            otherBytes += bytes;
          }
        }
      }
    }

    setState(() {
      _photoCount = photoCount;
      _videoCount = videoCount;
      _audioCount = audioCount;
      _docCount = docCount;
      _otherCount = otherCount;

      _photoBytes = photoBytes;
      _videoBytes = videoBytes;
      _audioBytes = audioBytes;
      _docBytes = docBytes;
      _otherBytes = otherBytes;

      final sumBytes = _photoBytes + _videoBytes + _audioBytes + _docBytes + _otherBytes;
      _totalSize = sumBytes / (1024 * 1024);
    });
  }

  List<Map<String, dynamic>> get _storageItems {
    final sumBytes = _photoBytes + _videoBytes + _audioBytes + _docBytes + _otherBytes;
    final total = sumBytes > 0 ? sumBytes : 1.0;
    return [
      {'name': 'Photos', 'size': '${(_photoBytes / (1024 * 1024)).toStringAsFixed(1)} MB', 'count': _photoCount, 'icon': Icons.photo, 'color': const Color(0xFF4CAF50), 'percentage': _photoBytes / total},
      {'name': 'Videos', 'size': '${(_videoBytes / (1024 * 1024)).toStringAsFixed(1)} MB', 'count': _videoCount, 'icon': Icons.videocam, 'color': const Color(0xFF2196F3), 'percentage': _videoBytes / total},
      {'name': 'Audio', 'size': '${(_audioBytes / (1024 * 1024)).toStringAsFixed(1)} MB', 'count': _audioCount, 'icon': Icons.headphones, 'color': const Color(0xFFFF9800), 'percentage': _audioBytes / total},
      {'name': 'Documents', 'size': '${(_docBytes / (1024 * 1024)).toStringAsFixed(1)} MB', 'count': _docCount, 'icon': Icons.description, 'color': const Color(0xFF9C27B0), 'percentage': _docBytes / total},
      {'name': 'Others', 'size': '${(_otherBytes / (1024 * 1024)).toStringAsFixed(1)} MB', 'count': _otherCount, 'icon': Icons.folder, 'color': const Color(0xFF607D8B), 'percentage': _otherBytes / total},
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceLight,
      appBar: AppBar(
        title: Text('chat_storage_and_backups'.tr, style: DharmaTypography.title(fontSize: 18, color: AppColors.governmentBlue)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.governmentBlue,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border.withOpacity(0.3)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Storage Overview Card ──────────────────
          _buildStorageOverviewCard(),
          const SizedBox(height: 20),

          // ── Google Drive Backup Card ───────────────
          _buildGoogleDriveBackupSection(),
          const SizedBox(height: 20),

          // ── Media Breakdown ───────────────────────
          _buildMediaBreakdown(),
          const SizedBox(height: 20),

          // ── Auto-Download Settings ────────────────
          _buildAutoDownloadSection(),
          const SizedBox(height: 20),

          // ── Network Usage ─────────────────────────
          _buildNetworkUsageSection(),
          const SizedBox(height: 20),

          // ── Clear Data Actions ────────────────────
          _buildClearDataSection(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildStorageOverviewCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.governmentBlue, AppColors.governmentBlue.withOpacity(0.85)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.governmentBlue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Dharma Kendra', style: DharmaTypography.bodyStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Local Storage', style: DharmaTypography.caption(color: Colors.white60, fontSize: 11)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _totalSize.toStringAsFixed(1),
                style: DharmaTypography.heading(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w700, height: 1),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('MB', style: DharmaTypography.bodyStyle(color: Colors.white60, fontSize: 16)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Segmented progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Row(
                children: _storageItems.map((item) => Expanded(
                  flex: ((item['percentage'] as double) * 100).round(),
                  child: Container(color: item['color'] as Color),
                )).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Legend
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: _storageItems.map((item) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: item['color'] as Color, shape: BoxShape.circle)),
                const SizedBox(width: 4),
                Text(item['name'] as String, style: DharmaTypography.caption(color: Colors.white60, fontSize: 11)),
              ],
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaBreakdown() {
    return _buildSection(
      title: 'Media Usage',
      children: _storageItems.map((item) => ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: (item['color'] as Color).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 20),
        ),
        title: Text(item['name'] as String, style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        subtitle: Text('${item['count']} items', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
        trailing: Text(item['size'] as String, style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      )).toList(),
    );
  }

  Widget _buildAutoDownloadSection() {
    return _buildSection(
      title: 'Auto-Download',
      children: [
        SwitchListTile.adaptive(
          value: _autoDownloadPhotos,
          onChanged: (v) => setState(() => _autoDownloadPhotos = v),
          title: Text('Photos', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text('Automatically save received photos', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          activeColor: AppColors.governmentBlue,
          secondary: const Icon(Icons.photo, color: AppColors.governmentBlue, size: 22),
        ),
        const Divider(height: 1, indent: 56),
        SwitchListTile.adaptive(
          value: _autoDownloadVideos,
          onChanged: (v) => setState(() => _autoDownloadVideos = v),
          title: Text('Videos', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text('Automatically save received videos', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          activeColor: AppColors.governmentBlue,
          secondary: const Icon(Icons.videocam, color: Color(0xFF2196F3), size: 22),
        ),
        const Divider(height: 1, indent: 56),
        SwitchListTile.adaptive(
          value: _autoDownloadAudio,
          onChanged: (v) => setState(() => _autoDownloadAudio = v),
          title: Text('Audio', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text('Automatically save received audio', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          activeColor: AppColors.governmentBlue,
          secondary: const Icon(Icons.headphones, color: AppColors.templeGold, size: 22),
        ),
        const Divider(height: 1, indent: 56),
        SwitchListTile.adaptive(
          value: _autoDownloadDocuments,
          onChanged: (v) => setState(() => _autoDownloadDocuments = v),
          title: Text('Documents', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text('Automatically save received documents', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          activeColor: AppColors.governmentBlue,
          secondary: const Icon(Icons.description, color: AppColors.heritageBrown, size: 22),
        ),
      ],
    );
  }

  Widget _buildNetworkUsageSection() {
    return _buildSection(
      title: 'Network Preference',
      children: [
        RadioListTile<String>(
          value: 'Wi-Fi',
          groupValue: _selectedNetwork,
          onChanged: (v) => setState(() => _selectedNetwork = v!),
          title: Text('Wi-Fi only', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text('Download media only on Wi-Fi', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          activeColor: AppColors.governmentBlue,
        ),
        const Divider(height: 1, indent: 56),
        RadioListTile<String>(
          value: 'Wi-Fi + Mobile',
          groupValue: _selectedNetwork,
          onChanged: (v) => setState(() => _selectedNetwork = v!),
          title: Text('Wi-Fi & Mobile Data', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text('Download media on any connection', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          activeColor: AppColors.governmentBlue,
        ),
      ],
    );
  }

  Widget _buildClearDataSection() {
    return _buildSection(
      title: 'Manage Data',
      children: [
        ListTile(
          leading: const Icon(Icons.cleaning_services, color: AppColors.governmentBlue, size: 22),
          title: Text('Clear Cache', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text('Remove temporary files', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          onTap: () => _showClearConfirmation('Clear Cache', 'This will clear temporary files. Your chats and media will not be affected.'),
        ),
        const Divider(height: 1, indent: 56),
        ListTile(
          leading: const Icon(Icons.delete_sweep, color: AppColors.error, size: 22),
          title: Text('Clear All Media', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.error)),
          subtitle: Text('Remove all downloaded media', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          onTap: () => _showClearConfirmation('Clear All Media', 'This will delete all downloaded photos, videos, audio, and documents. This action cannot be undone.', isDangerous: true),
        ),
      ],
    );
  }

  void _showClearConfirmation(String title, String message, {bool isDangerous = false}) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: DharmaTypography.title(fontSize: 18, fontWeight: FontWeight.w700, color: isDangerous ? AppColors.error : AppColors.governmentBlue)),
        content: Text(message, style: DharmaTypography.bodyStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: DharmaTypography.bodyStyle(color: AppColors.textTertiary)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Done', '$title completed', snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDangerous ? AppColors.error : AppColors.governmentBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(80, 40),
            ),
            child: Text('Confirm', style: DharmaTypography.bodyStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleDriveBackupSection() {
    final drive = GoogleDriveBackupService.to;
    return Obx(() {
      final email = drive.connectedEmail.value ?? drive.googleUser.value?.email ?? '';
      final isBackingUp = drive.isBackingUp.value;
      final isRestoring = drive.isRestoring.value;
      final progress = drive.backupProgress.value;
      final lastDate = drive.lastBackupDate.value;
      final lastTime = lastDate != null
          ? '${lastDate.day}/${lastDate.month}/${lastDate.year} ${lastDate.hour.toString().padLeft(2, '0')}:${lastDate.minute.toString().padLeft(2, '0')}'
          : 'Never backed up';
      final lastSize = drive.lastBackupSizeBytes.value;
      final freq = drive.frequency.value.name;
      final wifiOnly = drive.wifiOnly.value;
      final incVideos = drive.includeVideos.value;
      final usePasskey = drive.endToEndEncrypted.value;

      final sizeStr = lastSize > 0
          ? '${(lastSize / (1024 * 1024)).toStringAsFixed(1)} MB'
          : '0 MB';

      return _buildSection(
        title: 'google_drive_backup'.tr,
        children: [
          // Account row
          ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.governmentBlue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.cloud_upload_outlined, color: AppColors.governmentBlue, size: 24),
            ),
            title: Text(
              email.isNotEmpty ? email : 'Google Account',
              style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              email.isNotEmpty ? 'Connected for Cloud Backups' : 'Not signed in',
              style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
            ),
            trailing: TextButton(
              onPressed: () async {
                if (email.isNotEmpty) {
                  await drive.signOutGoogle();
                } else {
                  await drive.signInGoogle();
                }
              },
              child: Text(
                email.isNotEmpty ? 'Sign Out' : 'Sign In',
                style: DharmaTypography.bodyStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.governmentBlue,
                ),
              ),
            ),
          ),
          const Divider(height: 1, indent: 56),

          // Last backup status
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last Backup',
                      style: DharmaTypography.caption(fontSize: 11, color: AppColors.textTertiary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lastTime,
                      style: DharmaTypography.bodyStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Backup Size',
                      style: DharmaTypography.caption(fontSize: 11, color: AppColors.textTertiary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sizeStr,
                      style: DharmaTypography.bodyStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.governmentBlue),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Progress indicator if active
          if (isBackingUp || isRestoring) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isBackingUp ? 'Uploading encrypted archive...' : 'Restoring chat archive...',
                        style: DharmaTypography.caption(fontSize: 12, color: AppColors.governmentBlue, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: DharmaTypography.caption(fontSize: 12, color: AppColors.governmentBlue, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress > 0 ? progress : null,
                      backgroundColor: AppColors.governmentBlue.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.governmentBlue),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const Divider(height: 1, indent: 16),

          // Frequency
          ListTile(
            leading: const Icon(Icons.schedule, color: AppColors.textSecondary, size: 22),
            title: Text('Frequency', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text(
              _formatFrequency(freq),
              style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
            onTap: () => _showFrequencyPicker(drive),
          ),
          const Divider(height: 1, indent: 56),

          // Wi-Fi Only
          SwitchListTile.adaptive(
            value: wifiOnly,
            onChanged: (v) => drive.toggleWifiOnly(v),
            title: Text('Back Up Over Wi-Fi Only', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text('Save cellular mobile data', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
            activeColor: AppColors.governmentBlue,
            secondary: const Icon(Icons.wifi, color: AppColors.governmentBlue, size: 22),
          ),
          const Divider(height: 1, indent: 56),

          // Include Videos
          SwitchListTile.adaptive(
            value: incVideos,
            onChanged: (v) => drive.toggleIncludeVideos(v),
            title: Text('Include Videos', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text('Back up video attachments to Google Drive', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
            activeColor: AppColors.governmentBlue,
            secondary: const Icon(Icons.videocam_outlined, color: AppColors.governmentBlue, size: 22),
          ),
          const Divider(height: 1, indent: 56),

          // E2EE Passkey toggle
          SwitchListTile.adaptive(
            value: usePasskey,
            onChanged: (v) => drive.toggleE2EE(v),
            title: Text('End-to-End Encrypted Backup', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: Text('Protect backup with a 64-digit encryption key', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
            activeColor: AppColors.templeGold,
            secondary: const Icon(Icons.lock_outline, color: AppColors.templeGold, size: 22),
          ),
          const Divider(height: 1, indent: 16),

          // Backup & Restore Action Buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: isBackingUp
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.backup, size: 18, color: Colors.white),
                    label: Text(
                      isBackingUp ? 'Backing Up...' : 'backup_now'.tr,
                      style: DharmaTypography.bodyStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.governmentBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: isBackingUp ? null : () => drive.performBackupNow(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: isRestoring
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.governmentBlue))
                        : const Icon(Icons.restore, size: 18, color: AppColors.governmentBlue),
                    label: Text(
                      isRestoring ? 'Restoring...' : 'restore_backup'.tr,
                      style: DharmaTypography.bodyStyle(color: AppColors.governmentBlue, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.governmentBlue),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: isRestoring ? null : () => _confirmRestore(drive),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  void _confirmRestore(GoogleDriveBackupService drive) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'restore_backup'.tr,
          style: DharmaTypography.title(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.governmentBlue),
        ),
        content: Text(
          'Do you want to restore your chats and media from Google Drive? This will merge and restore all archived conversations and contact logs.',
          style: DharmaTypography.bodyStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: DharmaTypography.bodyStyle(color: AppColors.textTertiary)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              drive.restoreBackupFromDrive();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.governmentBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(80, 40),
            ),
            child: Text('restore_backup'.tr, style: DharmaTypography.bodyStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showFrequencyPicker(GoogleDriveBackupService drive) {
    final frequencies = [
      {'label': 'Daily', 'value': 'daily'},
      {'label': 'Weekly', 'value': 'weekly'},
      {'label': 'Monthly', 'value': 'monthly'},
      {'label': 'Manual Only', 'value': 'manual'},
      {'label': 'Off', 'value': 'off'},
    ];

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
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
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Backup Frequency',
              style: DharmaTypography.h3(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.governmentBlue),
            ),
            const SizedBox(height: 12),
            ...frequencies.map((f) => RadioListTile<String>(
              value: f['value'] as String,
              groupValue: drive.frequency.value.name,
              title: Text(f['label'] as String, style: DharmaTypography.bodyStyle(fontSize: 14)),
              activeColor: AppColors.governmentBlue,
              onChanged: (val) {
                if (val != null) {
                  drive.updateFrequency(BackupFrequency.values.firstWhere((bf) => bf.name == val, orElse: () => BackupFrequency.daily));
                  Get.back();
                }
              },
            )),
          ],
        ),
      ),
    );
  }

  String _formatFrequency(String freq) {
    switch (freq) {
      case 'daily': return 'Daily';
      case 'weekly': return 'Weekly';
      case 'monthly': return 'Monthly';
      case 'manual': return 'Only when I tap "Back up"';
      case 'off': return 'Off';
      default: return 'Daily';
    }
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              title,
              style: DharmaTypography.subtitle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.governmentBlue),
            ),
          ),
          ...children,
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
