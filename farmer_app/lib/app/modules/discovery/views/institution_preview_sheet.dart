import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/widgets/dharma_button.dart';
import '../../../core/widgets/bilingual_text.dart';
import '../../../core/discovery/sacred_time.dart';
import '../../../data/repositories/organization_follower_repository.dart';
import '../../../data/repositories/temple_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../sangha/controllers/sangha_controller.dart';
import '../../sangha/views/custom_chat_view.dart';

class InstitutionPreviewSheet extends StatefulWidget {
  final Map<String, dynamic> data;
  final String templeUid;

  const InstitutionPreviewSheet({
    super.key,
    required this.data,
    this.templeUid = '',
  });

  static void show(Map<String, dynamic> data, {String templeUid = ''}) {
    Get.bottomSheet(
      InstitutionPreviewSheet(data: data, templeUid: templeUid),
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    );
  }

  @override
  State<InstitutionPreviewSheet> createState() => _InstitutionPreviewSheetState();
}

class _InstitutionPreviewSheetState extends State<InstitutionPreviewSheet> {
  final _followRepo = OrganizationFollowerRepository();
  bool _isFollowing = false;
  int _followerCount = 0;
  bool _loadingFollow = false;

  List<Map<String, dynamic>> _rituals = [];
  Map<String, dynamic> _details = {};
  bool _isLoadingDetails = true;

  @override
  void initState() {
    super.initState();
    _loadFollowStatus();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final uid = widget.templeUid;
    if (uid.isEmpty) {
      if (mounted) setState(() => _isLoadingDetails = false);
      return;
    }
    try {
      final repo = TempleRepository();
      final results = await Future.wait([
        repo.getLiveRituals(uid),
        repo.getTempleDetails(uid),
      ]);
      if (mounted) {
        setState(() {
          _rituals = (results[0] as List<Map<String, dynamic>>);
          _details = (results[1] as Map<String, dynamic>?) ?? {};
          _isLoadingDetails = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingDetails = false);
    }
  }

  Widget _buildStatusRow(List<Map<String, dynamic>> rituals) {
    final sacredTime = SacredTime.fromSchedule(rituals);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _statusColor(sacredTime.status).withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(sacredTime.statusIcon, size: 16, color: _statusColor(sacredTime.status)),
              const SizedBox(width: 6),
              Text(
                sacredTime.statusLabel.toTitleCase(),
                style: DharmaTypography.bodyStyle(
                  color: _statusColor(sacredTime.status),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  text: sacredTime.statusLabel,
                ),
              ),
            ],
          ),
        ),
        if (sacredTime.nextEvent != null) ...[
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.warmWhite,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${'next'.tr.toTitleCase()}: ${sacredTime.nextEvent!.label.toTitleCase()} ${sacredTime.timeUntilLabel.isNotEmpty ? "${DharmaTypography.middleDot} ${sacredTime.timeUntilLabel}" : ""}',
              style: DharmaTypography.caption(fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _loadFollowStatus() async {
    final id = (widget.templeUid.isNotEmpty ? widget.templeUid : null) ??
        widget.data['uid']?.toString() ??
        widget.data['id']?.toString() ??
        '';
    if (id.isEmpty) return;
    try {
      final userId = _getUserId();
      final orgType = widget.data['type']?.toString() ?? 'temple';
      bool following = false;
      if (Get.isRegistered<SanghaController>()) {
        following = Get.find<SanghaController>().isOrgFollowed(id);
      }
      if (!following) {
        following = await _followRepo.isFollowing(userId, id, orgType);
      }
      final count = await _followRepo.getFollowerCount(id, orgType);
      if (mounted) {
        setState(() {
          _isFollowing = following;
          _followerCount = count;
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleFollow() async {
    final id = (widget.templeUid.isNotEmpty ? widget.templeUid : null) ??
        widget.data['uid']?.toString() ??
        widget.data['id']?.toString() ??
        '';
    if (id.isEmpty) return;
    setState(() => _loadingFollow = true);
    try {
      if (_isFollowing) {
        setState(() {
          _isFollowing = false;
          _followerCount = (_followerCount - 1).clamp(0, 999999);
        });
        if (Get.isRegistered<SanghaController>()) {
          await Get.find<SanghaController>().unfollowInstitution(id);
        } else {
          final userId = _getUserId();
          await _followRepo.unfollowOrganization(userId, id, 'temple');
        }
      } else {
        setState(() {
          _isFollowing = true;
          _followerCount += 1;
        });
        _showFollowMagic(id);
        if (Get.isRegistered<SanghaController>()) {
          await Get.find<SanghaController>().followInstitution({
            ...widget.data,
            'uid': id,
            'entity_id': id,
            'entity_type': 'temple',
          });
        } else {
          final userId = _getUserId();
          await _followRepo.followOrganization(userId, id, 'temple');
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingFollow = false);
  }

  void _showFollowMagic(String orgId) {
    final name = widget.data['name']?.toString() ?? 'Institution';
    Get.closeCurrentSnackbar();
    Get.snackbar(
      'following_msg'.trParams({'name': name}),
      'updates_chat_msg'.tr,
      backgroundColor: AppColors.governmentBlue.withOpacity(0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.favorite, color: Colors.white),
    );
  }

  String _getUserId() {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && user.id.isNotEmpty && user.id != '00000000-0000-0000-0000-000000000000') {
        return user.id;
      }
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
      return '1';
    } catch (_) {
      return '1';
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = {...widget.data, ..._details};
    final name = data['name']?.toString() ?? 'Sacred Place';
    final deity = data['deity']?.toString();
    final city = data['city']?.toString();
    final state = data['state']?.toString();
    final description = data['description']?.toString();
    final uid = data['uid']?.toString() ?? data['id']?.toString() ?? '';
    final mergedRituals = _rituals.isNotEmpty ? _rituals : (widget.data['rituals'] as List<Map<String, dynamic>>? ?? []);

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.heritageBrownLight.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Banner area
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.templeGold.withOpacity(0.15),
                  image: data['imageUrl'] != null
                      ? DecorationImage(
                          image: NetworkImage(data['imageUrl']),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: Container(
                  alignment: Alignment.bottomLeft,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.75),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: DharmaTypography.heading(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          text: name,
                        ),
                      ),
                      if (deity != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.brightness_5, color: AppColors.templeGold, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              deity.toTitleCase(),
                              style: DharmaTypography.bodyStyle(
                                color: AppColors.warmWhite.withOpacity(0.85),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                                text: deity,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status row
                    if (_isLoadingDetails) ...[
                      Row(
                        children: [
                          _ShimmerBox(width: 100, height: 32, borderRadius: 20),
                          const SizedBox(width: 12),
                          _ShimmerBox(width: 150, height: 32, borderRadius: 20),
                        ],
                      ),
                    ] else ...[
                      _buildStatusRow(mergedRituals),
                    ],
                    const SizedBox(height: 16),

                    // Stats row
                    if (_isLoadingDetails) ...[
                      Row(
                        children: [
                          _ShimmerBox(width: 80, height: 20, borderRadius: 4),
                          const SizedBox(width: 16),
                          _ShimmerBox(width: 80, height: 20, borderRadius: 4),
                          const SizedBox(width: 16),
                          _ShimmerBox(width: 80, height: 20, borderRadius: 4),
                        ],
                      ),
                    ] else ...[
                      Row(
                        children: [
                          _statChip('$_followerCount', 'followers'.tr, Icons.favorite_border),
                          const SizedBox(width: 16),
                          _statChip('${mergedRituals.length}', 'events'.tr, Icons.event),
                          const SizedBox(width: 16),
                          _statChip('--', 'today'.tr, Icons.people),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),

                    // Primary actions
                    Row(
                      children: [
                        Expanded(
                          child: DharmaButton(
                            label: (_isFollowing ? 'chat'.tr : 'follow'.tr).toTitleCase(),
                            icon: _isFollowing ? Icons.chat_bubble_outline : Icons.add,
                            onPressed: _isFollowing
                                ? () {
                                    Get.back();
                                    Get.to(() => CustomChatView(entity: {
                                      'entity_id': uid,
                                      'id': uid,
                                      'name': name,
                                      'entity_type': 'temple',
                                      'avatar': data['imageUrl'],
                                    }));
                                  }
                                : (_loadingFollow ? () {} : _toggleFollow),
                            isPrimary: true,
                          ),
                        ),
                        if (_isFollowing) ...[
                          const SizedBox(width: 8),
                          _iconAction(Icons.favorite, AppColors.governmentBlue, _loadingFollow ? () {} : _toggleFollow),
                        ],
                        const SizedBox(width: 8),
                        _iconAction(Icons.navigation, AppColors.governmentBlue, () {
                          Get.back();
                          // navigate
                        }),
                        const SizedBox(width: 8),
                        _iconAction(Icons.phone, AppColors.libertyGreen, () {
                          // call
                        }),
                        const SizedBox(width: 8),
                        _iconAction(Icons.share, AppColors.templeGold, () {
                          // share
                        }),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Secondary sections
                    Text(
                      'explore'.tr.toTitleCase(),
                      style: DharmaTypography.mono(letterSpacing: 2, fontSize: 11, color: AppColors.templeGold),
                    ),
                    const SizedBox(height: 12),
                    _sectionGrid(uid, name),
                    const SizedBox(height: 24),

                    // Description
                    if (_isLoadingDetails) ...[
                      _ShimmerBox(width: double.infinity, height: 14),
                      const SizedBox(height: 8),
                      _ShimmerBox(width: double.infinity, height: 14),
                      const SizedBox(height: 8),
                      _ShimmerBox(width: 180, height: 14),
                      const SizedBox(height: 24),
                    ] else if (description != null && description.isNotEmpty) ...[
                      Text(
                        description,
                        style: DharmaTypography.body(height: 1.5, fontSize: 13, text: description),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Aarti Schedule
                    if (mergedRituals.isNotEmpty) ...[
                      Text(
                        'aarti_schedule'.tr.toTitleCase(),
                        style: DharmaTypography.mono(letterSpacing: 2, fontSize: 11, color: AppColors.templeGold),
                      ),
                      const SizedBox(height: 12),
                      ...mergedRituals.map((r) {
                        final time = r['time']?.toString() ?? '';
                        final event = r['event']?.toString() ?? '';
                        final status = r['status']?.toString() ?? '';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              DharmaSacredTerm.aarti(
                                layout: DharmaSacredTermLayout.chip,
                                fontSize: 11,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.toTitleCase(),
                                      style: DharmaTypography.body(fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      time,
                                      style: DharmaTypography.mono(fontSize: 11, color: AppColors.textTertiary),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: status == 'Live' ? AppColors.success.withOpacity(0.12) : AppColors.warmWhite,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  status.toTitleCase(),
                                  style: DharmaTypography.caption(
                                    fontSize: 10,
                                    color: status == 'Live' ? AppColors.success : AppColors.textTertiary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                    ],

                    // Puja & Seva Offerings
                    Text(
                      'sacred_offerings_seva'.tr.toTitleCase(),
                      style: DharmaTypography.mono(letterSpacing: 2, fontSize: 11, color: AppColors.templeGold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.templeGold.withOpacity(0.2)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DharmaSacredTerm.puja(
                                  layout: DharmaSacredTermLayout.chip,
                                  fontSize: 11,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'archana_abhishek'.tr.toTitleCase(),
                                  style: DharmaTypography.body(fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.templeGold.withOpacity(0.2)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DharmaSacredTerm.seva(
                                  layout: DharmaSacredTermLayout.chip,
                                  fontSize: 11,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'annadanam_seva'.tr.toTitleCase(),
                                  style: DharmaTypography.body(fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Pilgrimage & Yatra Information
                    Text(
                      'pilgrimage_sacred_yatra'.tr.toTitleCase(),
                      style: DharmaTypography.mono(letterSpacing: 2, fontSize: 11, color: AppColors.templeGold),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.templeGold.withOpacity(0.15)),
                      ),
                      child: Row(
                        children: [
                          DharmaSacredTerm.yatra(
                            layout: DharmaSacredTermLayout.chip,
                            fontSize: 12,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'sacred_pilgrimage_circuit'.tr.toTitleCase(),
                                  style: DharmaTypography.title(fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'connected_char_dham'.tr,
                                  style: DharmaTypography.caption(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Architecture & Heritage
                    if (_isLoadingDetails) ...[
                      _ShimmerBox(width: 180, height: 12, borderRadius: 4),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.templeGold.withOpacity(0.15)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ShimmerBox(width: 120, height: 12, borderRadius: 4),
                            const SizedBox(height: 8),
                            _ShimmerBox(width: double.infinity, height: 14, borderRadius: 4),
                            const SizedBox(height: 16),
                            _ShimmerBox(width: 80, height: 12, borderRadius: 4),
                            const SizedBox(height: 8),
                            _ShimmerBox(width: 200, height: 14, borderRadius: 4),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ] else if (data['materials'] != null || data['structural_notes'] != null || data['lineage'] != null) ...[
                      Text(
                        'heritage_architecture'.tr.toTitleCase(),
                        style: DharmaTypography.mono(letterSpacing: 2, fontSize: 11, color: AppColors.templeGold),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.templeGold.withOpacity(0.15)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (data['lineage'] != null && data['lineage'].toString().isNotEmpty) ...[
                              _infoRow('lineage_parampara'.tr, data['lineage'].toString()),
                            ],
                            if (data['materials'] != null && data['materials'].toString().isNotEmpty) ...[
                              if (data['lineage'] != null && data['lineage'].toString().isNotEmpty) const Divider(height: 16),
                              _infoRow('main_materials'.tr, data['materials'].toString()),
                            ],
                            if (data['structural_notes'] != null && data['structural_notes'].toString().isNotEmpty) ...[
                              if ((data['lineage'] != null && data['lineage'].toString().isNotEmpty) || (data['materials'] != null && data['materials'].toString().isNotEmpty)) const Divider(height: 16),
                              _infoRow('structural_style'.tr, data['structural_notes'].toString()),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Facilities & Services
                    if (_isLoadingDetails) ...[
                      _ShimmerBox(width: 140, height: 12, borderRadius: 4),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.templeGold.withOpacity(0.15)),
                        ),
                        child: _ShimmerBox(width: double.infinity, height: 14, borderRadius: 4),
                      ),
                      const SizedBox(height: 24),
                    ] else if (data['facilities'] != null && data['facilities'].toString().isNotEmpty) ...[
                      Text(
                        'facilities_services'.tr.toTitleCase(),
                        style: DharmaTypography.mono(letterSpacing: 2, fontSize: 11, color: AppColors.templeGold),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.templeGold.withOpacity(0.15)),
                        ),
                        child: Text(
                          data['facilities'].toString(),
                          style: DharmaTypography.body(fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Visitor Notes
                    if (_isLoadingDetails) ...[
                      _ShimmerBox(width: 160, height: 12, borderRadius: 4),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.templeGold.withOpacity(0.15)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ShimmerBox(width: double.infinity, height: 14, borderRadius: 4),
                            const SizedBox(height: 8),
                            _ShimmerBox(width: 220, height: 14, borderRadius: 4),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ] else if (data['visitor_info'] != null && data['visitor_info'].toString().isNotEmpty) ...[
                      Text(
                        'pilgrim_experience'.tr.toTitleCase(),
                        style: DharmaTypography.mono(letterSpacing: 2, fontSize: 11, color: AppColors.templeGold),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.templeGold.withOpacity(0.15)),
                        ),
                        child: Text(
                          data['visitor_info'].toString(),
                          style: DharmaTypography.body(fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Location
                    if (city != null) ...[
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14, color: AppColors.heritageBrownLight),
                          const SizedBox(width: 6),
                          Text('$city${state != null && state.toString().isNotEmpty ? ", $state" : ""}'.toTitleCase(),
                              style: DharmaTypography.caption(fontSize: 12)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: DharmaTypography.caption(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.heritageBrownLight)),
        const SizedBox(height: 4),
        Text(value, style: DharmaTypography.body(fontSize: 12, height: 1.4, color: AppColors.heritageBrown)),
      ],
    );
  }

  Color _statusColor(DarshanStatus status) {
    switch (status) {
      case DarshanStatus.open:
        return AppColors.libertyGreen;
      case DarshanStatus.closed:
        return Colors.redAccent;
      case DarshanStatus.aratiSoon:
        return AppColors.templeGold;
      case DarshanStatus.festivalActive:
        return Colors.deepOrange;
    }
  }

  Widget _statChip(String count, String label, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.heritageBrownLight),
        const SizedBox(width: 4),
        Text(count, style: DharmaTypography.h3(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.heritageBrown)),
        const SizedBox(width: 2),
        Text(label, style: DharmaTypography.caption(fontSize: 11, color: AppColors.heritageBrownLight)),
      ],
    );
  }

  Widget _iconAction(IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }

  Widget _sectionGrid(String uid, String name) {
    final sections = [
      _SectionItem('events'.tr, Icons.event, () {
        Get.back();
        Get.toNamed('/events-programs');
      }),
      _SectionItem('volunteer'.tr, Icons.volunteer_activism, () {
        Get.back();
        Get.toNamed('/volunteer-pool');
      }),
      _SectionItem('courses'.tr, Icons.school, () {
        Get.back();
        Get.toNamed('/learning-hub');
      }),
      _SectionItem('community'.tr, Icons.group, () {
        Get.back();
        if (uid.isNotEmpty) Get.toNamed('/hub/temple/$uid');
      }),
    ];

    return Row(
      children: sections.map((s) {
        return Expanded(
          child: GestureDetector(
            onTap: s.onTap,
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.templeGold.withOpacity(0.25),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.heritageBrown.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(s.icon, color: AppColors.templeGold, size: 24),
                  const SizedBox(height: 6),
                  Text(s.label, style: DharmaTypography.caption(fontSize: 11, color: AppColors.heritageBrown)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _ShimmerBox({
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = 8,
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _anim = Tween<double>(begin: 0.25, end: 0.6).animate(_ctrl);
    _ctrl.repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColors.heritageBrown.withOpacity(_anim.value),
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      ),
    );
  }
}

class _SectionItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  _SectionItem(this.label, this.icon, this.onTap);
}
