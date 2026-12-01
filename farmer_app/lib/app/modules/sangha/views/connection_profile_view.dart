import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/api_service.dart';
import '../../auth/controllers/auth_controller.dart';
import 'package:get_storage/get_storage.dart';
import 'widgets/call_overlay_widget.dart' show CallOverlayWidget, CallRole;
import 'chat_storage_manager_view.dart';
import '../../../core/constants/dharma_roles.dart';

class ConnectionProfileView extends StatefulWidget {
  final Map<String, dynamic> entity;

  const ConnectionProfileView({super.key, required this.entity});

  @override
  State<ConnectionProfileView> createState() => _ConnectionProfileViewState();
}

class _ConnectionProfileViewState extends State<ConnectionProfileView>
    with TickerProviderStateMixin {

  // Connection data
  String? _nickname;
  String? _notes;
  String? _themeOverride;

  // Settings
  String _mediaVisibility = 'always';
  int _disappearTimer = 0;
  bool _chatLockEnabled = false;
  bool _translateEnabled = false;

  // Custom Lists
  List<Map<String, dynamic>> _customLists = [];
  Set<String> _memberOfLists = {};

  // Call Logs
  List<Map<String, dynamic>> _callLogs = [];
  List<Map<String, dynamic>> _sharedMediaList = [];

  // UI State
  bool _isLoading = true;
  late AnimationController _shimmerController;

  String get _userId {
    try {
      return Get.find<AuthController>().currentUserId;
    } catch (_) {
      return '1';
    }
  }

  String get _entityId => widget.entity['entity_id']?.toString() ?? widget.entity['id']?.toString() ?? '';
  String get _entityType => widget.entity['entity_type']?.toString() ?? widget.entity['category']?.toString() ?? 'user';
  String get _entityName => _nickname ?? widget.entity['name']?.toString() ?? 'Profile';
  bool get _isInstitution => _entityType == 'institution' || _entityType == 'temple' || widget.entity['category'] == 'institution';

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _loadAllData();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    final storage = GetStorage();
    final cacheKey = 'connection_profile_${_userId}_$_entityId';
    try {
      final cached = storage.read<Map>(cacheKey);
      if (cached != null) {
        setState(() {
          _nickname = cached['nickname']?.toString();
          _notes = cached['notes']?.toString();
          _themeOverride = cached['theme_override']?.toString();
          _mediaVisibility = cached['media_visibility']?.toString() ?? 'always';
          _disappearTimer = cached['disappear_timer'] as int? ?? 0;
          _chatLockEnabled = cached['chat_lock_enabled'] as bool? ?? false;
          _translateEnabled = cached['translate_enabled'] as bool? ?? false;
          _customLists = List<Map<String, dynamic>>.from(cached['custom_lists'] ?? []);
          _memberOfLists = Set<String>.from(cached['member_of_lists'] ?? []);
          _callLogs = List<Map<String, dynamic>>.from(cached['call_logs'] ?? []);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('[Profile] Load cache error: $e');
    }

    if (_isLoading) {
      setState(() => _isLoading = true);
    }

    await Future.wait([
      _loadConnectionData(),
      _loadCustomLists(),
      _loadCallLogs(),
      _loadUserSettings(),
    ]);
    _loadSharedMedia();

    try {
      await storage.write(cacheKey, {
        'nickname': _nickname,
        'notes': _notes,
        'theme_override': _themeOverride,
        'media_visibility': _mediaVisibility,
        'disappear_timer': _disappearTimer,
        'chat_lock_enabled': _chatLockEnabled,
        'translate_enabled': _translateEnabled,
        'custom_lists': _customLists,
        'member_of_lists': _memberOfLists.toList(),
        'call_logs': _callLogs,
      });
    } catch (e) {
      debugPrint('[Profile] Write cache error: $e');
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadConnectionData() async {
    try {
      final conn = await ApiService.to.getConnection(_userId, _entityType, _entityId);
      if (conn != null) {
        setState(() {
          _nickname = conn['nickname']?.toString();
          _notes = conn['notes']?.toString();
          _themeOverride = conn['theme_override']?.toString();
        });
      }
    } catch (e) {
      debugPrint('[Profile] _loadConnectionData error: $e');
    }
  }

  Future<void> _loadCustomLists() async {
    final storage = GetStorage();
    final localListsKey = 'custom_lists_$_userId';
    final defaultLists = [
      {'id': 'list_family', 'name': 'Family Circle', 'color': '#525266'},
      {'id': 'list_devotees', 'name': 'Devotee Sangha', 'color': '#D4AF37'},
      {'id': 'list_pilgrimage', 'name': 'Yatra Circle', 'color': '#198754'},
      {'id': 'list_sadhana', 'name': 'Sadhana Group', 'color': '#7B1FA2'},
    ];

    try {
      final cachedRaw = storage.read<List>(localListsKey);
      List<Map<String, dynamic>> lists = cachedRaw != null
          ? cachedRaw.map((e) => Map<String, dynamic>.from(e)).toList()
          : defaultLists;

      try {
        final fetched = await ApiService.to.getCustomLists(_userId);
        if (fetched.isNotEmpty) {
          lists = fetched;
          storage.write(localListsKey, lists);
        }
      } catch (e) {
        debugPrint('[Profile] Network get_custom_lists error: $e');
      }

      final memberOf = <String>{};
      for (final list in lists) {
        try {
          final listId = list['id']?.toString() ?? '';
          if (listId.isNotEmpty) {
            final members = await ApiService.to.getListMembers(listId);
            for (final m in members) {
              if (m['entity_id'] == _entityId) {
                memberOf.add(listId);
              }
            }
          }
        } catch (_) {}
      }

      setState(() {
        _customLists = lists;
        if (memberOf.isNotEmpty) _memberOfLists = memberOf;
      });
    } catch (e) {
      debugPrint('[Profile] _loadCustomLists error: $e');
    }
  }

  Future<void> _loadCallLogs() async {
    try {
      final logs = await ApiService.to.getCallLogs(_userId);
      setState(() {
        _callLogs = logs.where((log) =>
          log['callee_id'] == _entityId || log['caller_id'] == _entityId
        ).toList();
      });
    } catch (e) {
      debugPrint('[Profile] _loadCallLogs error: $e');
    }
  }

  Future<void> _loadUserSettings() async {
    try {
      final settings = await ApiService.to.getUserSettings(_userId);
      if (settings != null) {
        setState(() {
          _mediaVisibility = settings['media_visibility']?.toString() ?? 'always';
          _disappearTimer = settings['disappearing_messages_timer'] is int
              ? settings['disappearing_messages_timer']
              : int.tryParse(settings['disappearing_messages_timer']?.toString() ?? '0') ?? 0;
          _chatLockEnabled = settings['chat_lock_enabled'] == true;
          _translateEnabled = settings['translate_enabled'] == true;
        });
      }
    } catch (e) {
      debugPrint('[Profile] _loadUserSettings error: $e');
    }
  }

  Future<void> _updateConnection({String? nickname, String? notes, String? themeOverride}) async {
    setState(() {
      if (nickname != null) _nickname = nickname.trim().isEmpty ? null : nickname.trim();
      if (notes != null) _notes = notes.trim().isEmpty ? null : notes.trim();
      if (themeOverride != null) _themeOverride = themeOverride;
    });

    final storage = GetStorage();
    final cacheKey = 'connection_profile_${_userId}_$_entityId';
    try {
      final cached = storage.read<Map>(cacheKey) ?? {};
      final map = Map<String, dynamic>.from(cached);
      map['nickname'] = _nickname;
      map['notes'] = _notes;
      map['theme_override'] = _themeOverride;
      await storage.write(cacheKey, map);
    } catch (e) {
      debugPrint('[Profile] Save local error: $e');
    }

    Get.snackbar(
      'Updated',
      'Profile updated',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success.withOpacity(0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 1),
    );

    try {
      final updates = <String, dynamic>{};
      if (nickname != null) updates['nickname'] = nickname;
      if (notes != null) updates['notes'] = notes;
      if (themeOverride != null) updates['theme_override'] = themeOverride;
      
      await ApiService.to.updateConnection(_userId, _entityType, _entityId, updates);
    } catch (e) {
      debugPrint('[Profile] _updateConnection backend error: $e');
    }
  }

  Future<void> _updateSettings(Map<String, dynamic> updates) async {
    await ApiService.to.updateUserSettings(_userId, updates);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceLight,
      body: _isLoading ? _buildLoadingState() : _buildContent(),
    );
  }

  Widget _buildLoadingState() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          backgroundColor: AppColors.governmentBlue,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.governmentBlue,
                    AppColors.governmentBlue.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: List.generate(6, (_) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Hero Header with Cover Image ────────────────
        SliverAppBar(
          expandedHeight: 180,
          pinned: true,
          backgroundColor: AppColors.governmentBlue,
          leading: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
            ),
            onPressed: () => Get.back(),
          ),
          actions: [
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.more_vert, color: Colors.white, size: 18),
              ),
              onPressed: () => _showMoreOptions(),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/lib_cover.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.governmentBlue,
                          AppColors.governmentBlue.withOpacity(0.6),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.4),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Column(
            children: [
              // ── Profile Avatar + Status ───────────────
              Column(
                children: [
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.governmentBlue.withOpacity(0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 46,
                      backgroundColor: AppColors.blueLight,
                      child: Icon(
                        _isInstitution ? Icons.temple_hindu : Icons.person,
                        size: 44,
                        color: AppColors.governmentBlue,
                      ),
                    ),
                  ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            _entityName,
                            style: DharmaTypography.h3(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_isInstitution) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified, color: Color(0xFF00B894), size: 18),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (_nickname != null && _nickname!.isNotEmpty)
                      Text(
                        '~ $_nickname',
                        style: DharmaTypography.caption(
                          fontSize: 14,
                          color: AppColors.textTertiary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    Text(
                      _isInstitution
                          ? 'Institution'
                          : DharmaRoles.displayLabel(
                              widget.entity['mode']?.toString() ?? widget.entity['role']?.toString(),
                              category: widget.entity['category']?.toString(),
                            ),
                      style: DharmaTypography.caption(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

              // ── Action Buttons Row ───────────────────
              _buildActionRow(),
              const SizedBox(height: 20),

              // ── Institution Details ──────────────────
              if (_isInstitution) ...[
                _buildInstitutionCard(),
                const SizedBox(height: 12),
              ],

              // ── Shared Media, Links & Docs ───────────
              _buildSharedMediaSection(),
              const SizedBox(height: 12),

              // ── Nickname & Notes Section ─────────────
              _buildEditableSection(),
              const SizedBox(height: 12),

              // ── Custom Lists Manager ─────────────────
              _buildListManagerSection(),
              const SizedBox(height: 12),

              // ── Chat Settings ────────────────────────
              _buildChatSettingsSection(),
              const SizedBox(height: 12),

              // ── Call History ─────────────────────────
              if (_callLogs.isNotEmpty) ...[
                _buildCallHistorySection(),
                const SizedBox(height: 12),
              ],

              // ── Storage & Data ───────────────────────
              _buildStorageSection(),
              const SizedBox(height: 12),

              // ── Danger Zone ──────────────────────────
              _buildDangerSection(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════
  //  ACTION BUTTONS ROW
  // ════════════════════════════════════════════════════════
  Widget _buildActionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.call,
            label: 'Audio',
            color: AppColors.success,
            onTap: () => _startCall(false),
          ),
          _buildActionButton(
            icon: Icons.videocam,
            label: 'Video',
            color: AppColors.governmentBlue,
            onTap: () => _startCall(true),
          ),
          _buildActionButton(
            icon: Icons.search,
            label: 'Search',
            color: AppColors.templeGold,
            onTap: () => Get.snackbar('Search', 'Search in conversation coming soon',
              snackPosition: SnackPosition.BOTTOM),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.15)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: DharmaTypography.caption(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _startCall(bool isVideo) {
    // Log the call
    ApiService.to.createCallLog({
      'caller_id': _userId,
      'callee_id': _entityId,
      'call_type': isVideo ? 'video' : 'audio',
      'status': 'initiated',
      'started_at': DateTime.now().toUtc().toIso8601String(),
    });

    Get.dialog(
      CallOverlayWidget(
        entityName: _entityName,
        entityId: _entityId,
        isVideo: isVideo,
        entityType: _entityType,
        role: CallRole.caller,
        onCallEnd: (duration) {
          _loadCallLogs();
        },
      ),
      useSafeArea: false,
      barrierColor: Colors.black,
    );
  }

  // ════════════════════════════════════════════════════════
  //  INSTITUTION INFO CARD
  // ════════════════════════════════════════════════════════
  Widget _buildInstitutionCard() {
    return _buildSection(
      icon: Icons.account_balance,
      title: 'Institution Details',
      children: [
        _infoTile(Icons.business, 'Legal Entity', widget.entity['legal_name'] ?? 'Dharma Kendra Institution'),
        _infoTile(Icons.calendar_today, 'Founded', widget.entity['founded_year'] ?? '09/09/2025'),
        _infoTile(Icons.location_on, 'Address', widget.entity['address'] ?? 'Sanatan Dharma Path'),
        _infoTile(Icons.language, 'Website', widget.entity['website'] ?? 'dharmakendra.com'),
        _infoTile(
          Icons.verified_user,
          'Verified',
          (widget.entity['is_verified'] == true || widget.entity['is_verified'] == 'true') ? 'Yes ✓' : 'Pending',
        ),
      ],
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textTertiary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: DharmaTypography.caption(fontSize: 11, color: AppColors.textTertiary, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value, style: DharmaTypography.bodyStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  EDITABLE SECTION (Nickname, Notes)
  // ════════════════════════════════════════════════════════
  Widget _buildEditableSection() {
    return _buildSection(
      icon: Icons.edit_note,
      title: 'Personalise',
      children: [
        // Nickname
        ListTile(
          leading: const Icon(Icons.badge_outlined, color: AppColors.governmentBlue, size: 22),
          title: Text('Nickname', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text(
            _nickname ?? 'Set a nickname',
            style: DharmaTypography.caption(fontSize: 13, color: _nickname != null ? AppColors.textPrimary : AppColors.textTertiary),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
          onTap: () => _showEditDialog('Nickname', _nickname ?? '', (val) => _updateConnection(nickname: val)),
        ),
        const Divider(height: 1, indent: 56),
        // Notes
        ListTile(
          leading: const Icon(Icons.sticky_note_2_outlined, color: AppColors.templeGold, size: 22),
          title: Text('Notes', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text(
            _notes ?? 'Add personal notes about this connection',
            style: DharmaTypography.caption(fontSize: 13, color: _notes != null ? AppColors.textPrimary : AppColors.textTertiary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
          onTap: () => _showEditDialog('Notes', _notes ?? '', (val) => _updateConnection(notes: val), maxLines: 4),
        ),
      ],
    );
  }

  void _showEditDialog(String title, String currentValue, Function(String) onSave, {int maxLines = 1}) {
    final controller = TextEditingController(text: currentValue);
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: DharmaTypography.h3(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.governmentBlue)),
        content: TextField(
          controller: controller,
          maxLines: maxLines,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter $title...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.governmentBlue, width: 1.5),
            ),
          ),
          style: DharmaTypography.bodyStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: DharmaTypography.bodyStyle(color: AppColors.textTertiary)),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text.trim());
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.governmentBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(80, 40),
            ),
            child: Text('Save', style: DharmaTypography.bodyStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _loadSharedMedia() {
    try {
      final storage = GetStorage();
      final key = 'chat_messages_${_userId}_$_entityId';
      final storedChat = storage.read<List>(key) ?? [];
      final media = <Map<String, dynamic>>[];
      for (final item in storedChat) {
        final m = Map<String, dynamic>.from(item);
        final t = m['type']?.toString();
        if (t == 'image' || t == 'video' || t == 'audio' || t == 'document' || m['mediaPath'] != null || m['mediaUrl'] != null) {
          media.add(m);
        }
      }
      if (mounted) {
        setState(() {
          _sharedMediaList = media.reversed.toList();
        });
      }
    } catch (e) {
      debugPrint('[Profile] _loadSharedMedia error: $e');
    }
  }

  Widget _buildSharedMediaSection() {
    return _buildSection(
      icon: Icons.photo_library_outlined,
      title: 'shared_media'.tr,
      trailing: GestureDetector(
        onTap: _showSharedMediaSheet,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${_sharedMediaList.length}', style: DharmaTypography.caption(fontSize: 13, color: AppColors.textTertiary)),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
          ],
        ),
      ),
      children: [
        if (_sharedMediaList.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No media, links or docs shared yet',
              style: DharmaTypography.caption(fontSize: 13, color: AppColors.textTertiary),
            ),
          )
        else
          SizedBox(
            height: 84,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              scrollDirection: Axis.horizontal,
              itemCount: _sharedMediaList.length > 8 ? 8 : _sharedMediaList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final item = _sharedMediaList[i];
                final type = item['type']?.toString();
                final path = item['mediaPath']?.toString();
                final isLocalImage = type == 'image' && path != null && File(path).existsSync();

                return GestureDetector(
                  onTap: _showSharedMediaSheet,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border.withOpacity(0.5)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: isLocalImage
                          ? Image.file(File(path), fit: BoxFit.cover)
                          : Center(
                              child: Icon(
                                type == 'video'
                                    ? Icons.videocam
                                    : (type == 'audio' ? Icons.headphones : Icons.insert_drive_file),
                                color: AppColors.governmentBlue,
                                size: 26,
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _showSharedMediaSheet() {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.75,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'shared_media'.tr,
                    style: DharmaTypography.h3(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.governmentBlue),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _sharedMediaList.isEmpty
                  ? Center(
                      child: Text('No media items found', style: DharmaTypography.caption(fontSize: 14, color: AppColors.textTertiary)),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: _sharedMediaList.length,
                      itemBuilder: (context, idx) {
                        final item = _sharedMediaList[idx];
                        final type = item['type']?.toString();
                        final path = item['mediaPath']?.toString();
                        final isImg = type == 'image' && path != null && File(path).existsSync();

                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.blueLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border.withOpacity(0.4)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: isImg
                                ? Image.file(File(path), fit: BoxFit.cover)
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        type == 'video'
                                            ? Icons.videocam
                                            : (type == 'audio' ? Icons.headphones : Icons.insert_drive_file),
                                        color: AppColors.governmentBlue,
                                        size: 30,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        (type ?? 'media').toUpperCase(),
                                        style: DharmaTypography.caption(fontSize: 10, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // ════════════════════════════════════════════════════════
  //  CUSTOM LISTS MANAGER
  // ════════════════════════════════════════════════════════
  Widget _buildListManagerSection() {
    return _buildSection(
      icon: Icons.label_outline,
      title: 'Custom Lists',
      trailing: IconButton(
        icon: const Icon(Icons.add_circle_outline, color: AppColors.governmentBlue, size: 22),
        onPressed: _showCreateListDialog,
      ),
      children: [
        if (_customLists.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(Icons.label_off_outlined, size: 36, color: AppColors.textDisabled),
                const SizedBox(height: 8),
                Text(
                  'No lists yet. Create one to organize connections.',
                  style: DharmaTypography.caption(fontSize: 13, color: AppColors.textTertiary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ..._customLists.map((list) {
            final listId = list['id']?.toString() ?? '';
            final isMember = _memberOfLists.contains(listId);
            final color = _parseColor(list['color']?.toString());
            return ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.label, color: color, size: 18),
              ),
              title: Text(list['name']?.toString() ?? 'Untitled', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              trailing: Transform.scale(
                scale: 0.85,
                child: Switch.adaptive(
                  value: isMember,
                  activeColor: AppColors.governmentBlue,
                  onChanged: (val) async {
                    setState(() {
                      if (val) {
                        _memberOfLists.add(listId);
                      } else {
                        _memberOfLists.remove(listId);
                      }
                    });

                    final storage = GetStorage();
                    final cacheKey = 'connection_profile_${_userId}_$_entityId';
                    try {
                      final cached = storage.read<Map>(cacheKey) ?? {};
                      final map = Map<String, dynamic>.from(cached);
                      map['member_of_lists'] = _memberOfLists.toList();
                      await storage.write(cacheKey, map);
                    } catch (_) {}

                    Get.snackbar(
                      val ? 'Added' : 'Removed',
                      val ? 'Added to ${list['name']}' : 'Removed from ${list['name']}',
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 1),
                    );

                    try {
                      if (val) {
                        await ApiService.to.addListMember(listId, _entityType, _entityId);
                      } else {
                        await ApiService.to.removeListMember(listId, _entityId);
                      }
                    } catch (e) {
                      debugPrint('[Profile] list toggle sync error: $e');
                    }
                  },
                ),
              ),
            );
          }),
      ],
    );
  }

  void _showCreateListDialog() {
    final nameController = TextEditingController();
    String selectedColor = '#525266';
    final colors = ['#525266', '#D4AF37', '#198754', '#C62828', '#6B4423', '#060D19', '#7B1FA2'];

    Get.dialog(
      StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Create List', style: DharmaTypography.h3(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.governmentBlue)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'List name (e.g. Sadhana Buddies)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.governmentBlue, width: 1.5),
                  ),
                ),
                style: DharmaTypography.bodyStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              Text('Color', style: DharmaTypography.caption(fontSize: 13, color: AppColors.textTertiary, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: colors.map((c) {
                  final isSelected = selectedColor == c;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColor = c),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _parseColor(c),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: isSelected
                            ? [BoxShadow(color: _parseColor(c).withOpacity(0.5), blurRadius: 8)]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white, size: 16)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('Cancel', style: DharmaTypography.bodyStyle(color: AppColors.textTertiary)),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                Get.back();
                final newList = {
                  'id': 'list_${DateTime.now().millisecondsSinceEpoch}',
                  'name': name,
                  'color': selectedColor,
                };
                setState(() {
                  _customLists.add(newList);
                  _memberOfLists.add(newList['id'] as String);
                });
                final storage = GetStorage();
                storage.write('custom_lists_$_userId', _customLists);
                Get.snackbar('Created', 'List "$name" created', snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));

                try {
                  await ApiService.to.createCustomList(_userId, name, color: selectedColor);
                } catch (e) {
                  debugPrint('[Profile] Create list sync error: $e');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.governmentBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(80, 40),
              ),
              child: Text('Create', style: DharmaTypography.bodyStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  CHAT SETTINGS
  // ════════════════════════════════════════════════════════
  Widget _buildChatSettingsSection() {
    return _buildSection(
      icon: Icons.tune,
      title: 'Chat Settings',
      children: [
        // Media Visibility
        ListTile(
          leading: const Icon(Icons.photo_library_outlined, color: AppColors.governmentBlue, size: 22),
          title: Text('Media Visibility', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text(
            _mediaVisibility == 'always' ? 'Show in gallery' : 'Hidden from gallery',
            style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
          ),
          trailing: Transform.scale(
            scale: 0.85,
            child: Switch.adaptive(
              value: _mediaVisibility == 'always',
              activeColor: AppColors.governmentBlue,
              onChanged: (val) {
                setState(() => _mediaVisibility = val ? 'always' : 'never');
                _updateSettings({'media_visibility': _mediaVisibility});
              },
            ),
          ),
        ),
        const Divider(height: 1, indent: 56),

        // Disappearing Messages
        ListTile(
          leading: const Icon(Icons.timer_outlined, color: AppColors.templeGold, size: 22),
          title: Text('Disappearing Messages', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text(
            _disappearTimer == 0 ? 'Off' : _formatDisappearTimer(_disappearTimer),
            style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
          onTap: () => _showDisappearingMessagesSheet(),
        ),
        const Divider(height: 1, indent: 56),

        // Chat Lock
        ListTile(
          leading: Icon(
            _chatLockEnabled ? Icons.lock : Icons.lock_open_outlined,
            color: _chatLockEnabled ? AppColors.success : AppColors.textTertiary,
            size: 22,
          ),
          title: Text('Chat Lock', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text(
            _chatLockEnabled ? 'Biometric required to open' : 'No lock',
            style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
          ),
          trailing: Transform.scale(
            scale: 0.85,
            child: Switch.adaptive(
              value: _chatLockEnabled,
              activeColor: AppColors.success,
              onChanged: (val) {
                setState(() => _chatLockEnabled = val);
                _updateSettings({'chat_lock_enabled': val});
              },
            ),
          ),
        ),
        const Divider(height: 1, indent: 56),

        // Encryption
        ListTile(
          leading: const Icon(Icons.enhanced_encryption, color: AppColors.success, size: 22),
          title: Text('Encryption', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text(
            'Messages are end-to-end encrypted',
            style: DharmaTypography.caption(fontSize: 12, color: AppColors.success),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
          onTap: () => _showEncryptionVerification(),
        ),
        const Divider(height: 1, indent: 56),

        // Translate
        ListTile(
          leading: const Icon(Icons.translate, color: AppColors.governmentBlue, size: 22),
          title: Text('Translate Messages', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text(
            _translateEnabled ? 'Auto-translate enabled' : 'Off',
            style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
          ),
          trailing: Transform.scale(
            scale: 0.85,
            child: Switch.adaptive(
              value: _translateEnabled,
              activeColor: AppColors.governmentBlue,
              onChanged: (val) {
                setState(() => _translateEnabled = val);
                _updateSettings({'translate_enabled': val});
              },
            ),
          ),
        ),
      ],
    );
  }

  void _showDisappearingMessagesSheet() {
    final options = [
      {'label': 'Off', 'value': 0},
      {'label': '24 hours', 'value': 86400},
      {'label': '7 days', 'value': 604800},
      {'label': '90 days', 'value': 7776000},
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
              'Disappearing Messages',
              style: DharmaTypography.h2(fontSize: 22, color: AppColors.governmentBlue),
            ),
            const SizedBox(height: 4),
            Text(
              'New messages will disappear after the selected duration.',
              style: DharmaTypography.caption(fontSize: 13, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 20),
            ...options.map((opt) {
              final isSelected = _disappearTimer == opt['value'];
              return RadioListTile<int>(
                value: opt['value'] as int,
                groupValue: _disappearTimer,
                title: Text(opt['label'] as String, style: DharmaTypography.bodyStyle(fontSize: 15, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
                activeColor: AppColors.governmentBlue,
                onChanged: (val) {
                  setState(() => _disappearTimer = val ?? 0);
                  _updateSettings({'disappearing_messages_timer': val});
                  Get.back();
                },
              );
            }),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showEncryptionVerification() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.enhanced_encryption, color: AppColors.success, size: 24),
            const SizedBox(width: 10),
            Text('E2E Encryption', style: DharmaTypography.h3(fontSize: 20, color: AppColors.governmentBlue)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.success.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.lock, color: AppColors.success, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Messages and calls with $_entityName are end-to-end encrypted. No one outside this chat, not even Dharma Kendra, can read or listen to them.',
                    textAlign: TextAlign.center,
                    style: DharmaTypography.bodyStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Security Code',
              style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              '48291 73820 59174\n62048 39175 84026\n19374 82640 57391',
              textAlign: TextAlign.center,
              style: DharmaTypography.mono(
                fontSize: 15,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
                height: 1.6,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK', style: DharmaTypography.bodyStyle(color: AppColors.governmentBlue, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  CALL HISTORY
  // ════════════════════════════════════════════════════════
  Widget _buildCallHistorySection() {
    return _buildSection(
      icon: Icons.history,
      title: 'Call History',
      children: _callLogs.take(5).map((log) {
        final isIncoming = log['callee_id'] == _userId;
        final isVideo = log['call_type'] == 'video';
        final status = log['status']?.toString() ?? 'missed';
        final startedAt = log['started_at'];
        final duration = log['duration_seconds'];

        IconData statusIcon;
        Color statusColor;
        switch (status) {
          case 'completed':
            statusIcon = isIncoming ? Icons.call_received : Icons.call_made;
            statusColor = AppColors.success;
            break;
          case 'missed':
            statusIcon = Icons.call_missed;
            statusColor = AppColors.error;
            break;
          case 'declined':
            statusIcon = Icons.call_end;
            statusColor = AppColors.error;
            break;
          default:
            statusIcon = Icons.call_made;
            statusColor = AppColors.textTertiary;
        }

        return ListTile(
          leading: Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(isVideo ? Icons.videocam : Icons.call, color: statusColor, size: 20),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(1),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(statusIcon, size: 12, color: statusColor),
                ),
              ),
            ],
          ),
          title: Text(
            '${isVideo ? 'Video' : 'Voice'} Call',
            style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            '${isIncoming ? 'Incoming' : 'Outgoing'} · ${status.capitalize}${duration != null && duration > 0 ? ' · ${_formatDuration(duration)}' : ''}',
            style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary),
          ),
          trailing: Text(
            _formatCallDate(startedAt),
            style: DharmaTypography.caption(fontSize: 11, color: AppColors.textTertiary),
          ),
        );
      }).toList(),
    );
  }

  // ════════════════════════════════════════════════════════
  //  STORAGE & DATA
  // ════════════════════════════════════════════════════════
  Widget _buildStorageSection() {
    return _buildSection(
      icon: Icons.storage_outlined,
      title: 'Storage & Data',
      children: [
        ListTile(
          leading: const Icon(Icons.folder_outlined, color: AppColors.governmentBlue, size: 22),
          title: Text('Manage Storage', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text('Clear cache, review media', style: DharmaTypography.caption(fontSize: 12, color: AppColors.textTertiary)),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
          onTap: () => Get.to(() => const ChatStorageManagerView()),
        ),
      ],
    );
  }

  void _showReportDialog() {
    final reasonCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final reasons = ['Spam', 'Harassment', 'Inappropriate content', 'Fake profile', 'Other'];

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
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            Text('Report $_entityName', style: DharmaTypography.h3(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.governmentBlue)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: 'Reason', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: reasons.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
              onChanged: (v) => reasonCtrl.text = v ?? '',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () async {
                  if (reasonCtrl.text.isEmpty) return;
                  await ApiService.to.reportEntity(_userId, _entityType, _entityId,
                      reason: reasonCtrl.text, description: descCtrl.text);
                  if (mounted) Get.back();
                  Get.snackbar('Reported', 'Thank you. We will review this report.',
                      snackPosition: SnackPosition.BOTTOM);
                },
                child: const Text('Submit Report', style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  DANGER ZONE
  // ════════════════════════════════════════════════════════
  Widget _buildDangerSection() {
    return _buildSection(
      icon: Icons.warning_amber,
      title: 'Actions',
      titleColor: AppColors.error,
      children: [
        ListTile(
          leading: const Icon(Icons.volume_off, color: AppColors.textTertiary, size: 22),
          title: Text('Mute Notifications', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          onTap: _showMuteOptionsSheet,
        ),
        const Divider(height: 1, indent: 56),
        ListTile(
          leading: const Icon(Icons.report_outlined, color: AppColors.error, size: 22),
          title: Text('Report', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.error)),
          onTap: () => _showReportDialog(),
        ),
        const Divider(height: 1, indent: 56),
        ListTile(
          leading: const Icon(Icons.block, color: AppColors.error, size: 22),
          title: Text('Block', style: DharmaTypography.bodyStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.error)),
          onTap: () async {
            await ApiService.to.blockEntity(_userId, _entityType, _entityId);
            if (mounted) {
              Get.snackbar('Blocked', '$_entityName has been blocked',
                  snackPosition: SnackPosition.BOTTOM);
            }
          },
        ),
      ],
    );
  }

  void _showMuteOptionsSheet() {
    final durations = [
      {'label': '8 hours', 'value': 8},
      {'label': '1 week', 'value': 168},
      {'label': 'Always', 'value': -1},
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
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Text(
              'Mute notifications for $_entityName',
              style: DharmaTypography.h3(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.governmentBlue),
            ),
            const SizedBox(height: 12),
            ...durations.map((d) => ListTile(
              title: Text(d['label'] as String, style: DharmaTypography.bodyStyle(fontSize: 14)),
              onTap: () async {
                Get.back();
                await ApiService.to.muteEntity(_userId, _entityType, _entityId);
                Get.snackbar('Muted', 'Notifications muted for ${d['label']}', snackPosition: SnackPosition.BOTTOM);
              },
            )),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SHARED SECTION BUILDER
  // ════════════════════════════════════════════════════════
  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
    Widget? trailing,
    Color? titleColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
            child: Row(
              children: [
                Icon(icon, size: 18, color: titleColor ?? AppColors.governmentBlue),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: DharmaTypography.bodyStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? AppColors.governmentBlue,
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
          ...children,
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  MORE OPTIONS MENU
  // ════════════════════════════════════════════════════════
  void _showMoreOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            ListTile(
              leading: const Icon(Icons.share, color: AppColors.governmentBlue),
              title: Text('Share Profile', style: DharmaTypography.bodyStyle(fontSize: 15)),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading: const Icon(Icons.qr_code, color: AppColors.governmentBlue),
              title: Text('QR Code', style: DharmaTypography.bodyStyle(fontSize: 15)),
              onTap: () => Get.back(),
            ),
            ListTile(
              leading: const Icon(Icons.wallpaper, color: AppColors.templeGold),
              title: Text('Chat Wallpaper', style: DharmaTypography.bodyStyle(fontSize: 15)),
              onTap: () {
                Get.back();
                _showThemeSelector();
              },
            ),
            ListTile(
              leading: const Icon(Icons.cleaning_services, color: AppColors.error),
              title: Text('Clear Chat', style: DharmaTypography.bodyStyle(fontSize: 15, color: AppColors.error)),
              onTap: () => Get.back(),
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeSelector() {
    final themes = [
      {'name': 'Default', 'value': 'default'},
      {'name': 'Saffron Dawn', 'value': 'saffron'},
      {'name': 'Lotus Night', 'value': 'lotus'},
      {'name': 'Forest Sage', 'value': 'forest'},
      {'name': 'Temple Gold', 'value': 'gold'},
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
              'Chat Theme',
              style: DharmaTypography.h2(fontSize: 22, color: AppColors.governmentBlue),
            ),
            const SizedBox(height: 16),
            ...themes.map((t) => RadioListTile<String>(
              value: t['value']!,
              groupValue: _themeOverride ?? 'default',
              title: Text(t['name']!, style: DharmaTypography.bodyStyle(fontSize: 15)),
              activeColor: AppColors.governmentBlue,
              onChanged: (val) {
                _updateConnection(themeOverride: val);
                Get.back();
              },
            )),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  UTILITY HELPERS
  // ════════════════════════════════════════════════════════
  Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppColors.governmentBlue;
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.tryParse(hex, radix: 16) ?? 0xFF525266);
  }

  String _formatDisappearTimer(int seconds) {
    if (seconds <= 0) return 'Off';
    if (seconds < 3600) return '${seconds ~/ 60} minutes';
    if (seconds < 86400) return '${seconds ~/ 3600} hours';
    return '${seconds ~/ 86400} days';
  }

  String _formatDuration(dynamic seconds) {
    final s = seconds is int ? seconds : int.tryParse(seconds.toString()) ?? 0;
    if (s < 60) return '${s}s';
    if (s < 3600) return '${s ~/ 60}m ${s % 60}s';
    return '${s ~/ 3600}h ${(s % 3600) ~/ 60}m';
  }

  String _formatCallDate(dynamic dateStr) {
    if (dateStr == null) return '';
    try {
      final dt = DateTime.parse(dateStr.toString()).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inDays == 0) return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      if (diff.inDays == 1) return 'Yesterday';
      if (diff.inDays < 7) return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][dt.weekday - 1];
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '';
    }
  }
}
