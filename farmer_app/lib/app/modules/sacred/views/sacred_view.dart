import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../core/utils/haptics_service.dart';
import '../../../core/widgets/dharma_sacred_term.dart';
import '../../../core/widgets/bilingual_text.dart';
import '../../../core/discovery/floating_cluster.dart';
import '../../../core/widgets/dharma_search_bar.dart';
import '../../../data/repositories/crowd_report_repository.dart';
import '../../../data/services/ambient_audio_service.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../../data/services/sacred_time_service.dart';
import '../../../data/services/watch_party_webrtc_service.dart';
import '../../../modules/discovery/views/institution_preview_sheet.dart';
import '../../../modules/discovery/views/search_sheet.dart';
import '../controllers/sacred_controller.dart';
import '../../auth/controllers/auth_controller.dart';

class SacredView extends GetView<SacredController> {
  const SacredView({super.key});

  SacredTimeService _ensureSacredTime() =>
      Get.isRegistered<SacredTimeService>() ? SacredTimeService.to : Get.put(SacredTimeService());

  WatchPartyWebRTCService _ensureWebRTC() =>
      Get.isRegistered<WatchPartyWebRTCService>() ? WatchPartyWebRTCService.to : Get.put(WatchPartyWebRTCService());

  @override
  Widget build(BuildContext context) {
    final audioService = Get.find<AmbientAudioService>();
    final crowdRepo = CrowdReportRepository();
    final sacredTime = _ensureSacredTime();
    final webrtc = _ensureWebRTC();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Obx(() {
              final virtualPos = controller.virtualLatLng.value;
              sacredTime.formattedGameTime.value;
              sacredTime.completedDutyKeys.length;
              final activeDuty = sacredTime.resolveActiveDuty(
                controller.resolvedGameRole(),
                city: controller.virtualCity.value,
              );
              return FlutterMap(
                mapController: controller.mapController,
                options: MapOptions(
                  initialCenter: const LatLng(27.579978, 77.6905025),
                  initialZoom: 15.0,
                  minZoom: 11.0,
                  onTap: (_, point) => controller.onMapTap(point),
                  onMapReady: controller.onMapReady,
                  onPositionChanged: controller.onPositionChanged,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.dharmakendra.darshan',
                  ),
                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      // Temples markers
                      ...controller.temples.map((temple) {
                        final lat = (temple['lat'] as num?)?.toDouble();
                        final lng = (temple['lng'] as num?)?.toDouble() ?? (temple['lon'] as num?)?.toDouble() ?? 0.0;
                        if (lat == null || lat == 0.0) {
                          return const Marker(point: LatLng(0, 0), child: SizedBox.shrink());
                        }
                        return Marker(
                          point: LatLng(lat, lng),
                          width: 90,
                          height: 100,
                          child: GestureDetector(
                            onTap: () => _onMarkerTap(temple),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.success,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: DharmaSacredTerm.aarti(
                                    layout: DharmaSacredTermLayout.inline,
                                    fontSize: 8,
                                    primaryColor: Colors.white,
                                    secondaryColor: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(color: AppColors.governmentBlue, width: 2.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.heritageBrown.withOpacity(0.15),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Icon(Icons.temple_hindu_outlined, size: 20, color: AppColors.governmentBlue),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.border, width: 1),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    (temple['name']?.toString() ?? '').toTitleCase(),
                                    style: DharmaTypography.caption(
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      // Active Role Duty Landmark Beacon
                      Marker(
                        point: LatLng(activeDuty.targetLat, activeDuty.targetLon),
                        width: 124,
                        height: 64,
                        child: GestureDetector(
                          onTap: () => _showRoleDutySheet(context, sacredTime),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: activeDuty.isCompleted ? AppColors.libertyGreen : AppColors.pitambarMustard,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.white, width: 1),
                                ),
                                child: Text(
                                  activeDuty.isCompleted
                                      ? 'Done · ${activeDuty.landmarkLabel}'
                                      : 'Duty · ${activeDuty.landmarkLabel}',
                                  style: DharmaTypography.caption(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: activeDuty.isCompleted ? Colors.white : AppColors.darkestInkBlue,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: activeDuty.isCompleted ? AppColors.libertyGreen : AppColors.templeGold,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  activeDuty.isCompleted ? Icons.check_circle : Icons.flag_rounded,
                                  size: 15,
                                  color: activeDuty.isCompleted ? AppColors.libertyGreen : AppColors.heritageBrown,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Self / Virtual Yatra Marker
                      if (controller.isVirtualYatra.value && virtualPos != null)
                        _buildSelfMarker(virtualPos)
                      else if (controller.currentPosition.value != null && !controller.isGpsOff.value)
                        _buildSelfMarker(
                          LatLng(
                            controller.currentPosition.value!.latitude,
                            controller.currentPosition.value!.longitude,
                          ),
                          isPrivacy: controller.isPrivacyMode.value,
                        )
                      else if (controller.isGpsOff.value && controller.lastKnownPosition != null)
                        _buildSelfMarker(
                          LatLng(
                            controller.lastKnownPosition!.latitude,
                            controller.lastKnownPosition!.longitude,
                          ),
                          isLastSeen: true,
                        ),

                      // Cross-Platform Pilgrims (3D MayaJagat & 2D Dharma Kendra Seekers)
                      ...RealtimeCommunicationService.to.participants.map((buddy) {
                        final lat = (buddy['lat'] as num?)?.toDouble();
                        final lng = (buddy['lon'] as num?)?.toDouble() ?? (buddy['lng'] as num?)?.toDouble();
                        final buddyUserId = buddy['user_id']?.toString() ?? '';

                        final selfUserId = Get.isRegistered<AuthController>()
                            ? Get.find<AuthController>().currentUserId
                            : '';
                        if (lat == null || lng == null || (lat == 0.0 && lng == 0.0) || buddyUserId == selfUserId) {
                          return const Marker(point: LatLng(0, 0), child: SizedBox.shrink());
                        }

                        final presenceBuddy = RealtimeCommunicationService.to.presenceData[buddyUserId];
                        String name = buddy['name']?.toString() ?? '';
                        if (name.isEmpty || name == 'Guest') {
                          name = presenceBuddy?['name']?.toString() ?? 'Pilgrim';
                        }
                        final clientType = buddy['client_type']?.toString() ?? buddy['mode']?.toString() ?? '2d';
                        final is3d = clientType == 'godot_3d' || clientType == '3d';
                        final roleStr = buddy['role']?.toString() ?? 'DEVOTEE';
                        final yaw = (buddy['yaw'] as num?)?.toDouble() ?? 0.0;
                        final alt = (buddy['alt'] as num?)?.toDouble() ?? (buddy['y'] as num?)?.toDouble() ?? 0.0;
                        final isSpeaking = buddy['is_speaking'] == true;
                        final vehicle = buddy['vehicle_type']?.toString() ?? '';
                        final altBadge = alt > 0.5 ? ' · ${alt.toStringAsFixed(1)}m' : '';
                        final badgeColor = is3d ? AppColors.governmentBlue : AppColors.libertyGreen;

                        return Marker(
                          point: LatLng(lat, lng),
                          width: 112,
                          height: 92,
                          child: GestureDetector(
                            onTap: () => _showPilgrimBottomSheet(context, buddy, name, is3d, webrtc, sacredTime),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: badgeColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: is3d ? Border.all(color: AppColors.templeGold, width: 1) : null,
                                  ),
                                  child: Text(
                                    '${is3d ? '3D' : '2D'} · $name${vehicle.isNotEmpty ? ' 🛺' : ''}$altBadge',
                                    style: DharmaTypography.caption(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (isSpeaking)
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.tealAccent.shade400, width: 2.5),
                                        ),
                                      ),
                                    Transform.rotate(
                                      angle: yaw,
                                      child: Container(
                                        height: 32,
                                        width: 32,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                          border: Border.all(
                                            color: is3d ? AppColors.templeGold : AppColors.libertyGreen,
                                            width: 2.2,
                                          ),
                                        ),
                                        child: Icon(
                                          is3d ? Icons.navigation : Icons.person,
                                          size: 16,
                                          color: badgeColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  roleStr.toLowerCase().toTitleCase(),
                                  style: DharmaTypography.caption(
                                    color: badgeColor,
                                    fontSize: 7,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              );
            }),
          ),

          // Privacy mode overlay
          Obx(() {
            if (!controller.isPrivacyMode.value) return const SizedBox.shrink();
            return Positioned.fill(
              child: Container(
                color: AppColors.governmentBlue.withOpacity(0.04),
                child: SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 80),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.governmentBlue,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.masks_outlined, size: 16, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              'your_identity_is_now_hidden'.tr,
                              style: DharmaTypography.body(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          // Search bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.horizontalPadding,
                8,
                AppSpacing.horizontalPadding,
                0,
              ),
              child: DharmaSearchBar(
                onTap: () => SearchSheet.show(),
              ),
            ),
          ),

          // Global Clock, Virtual Yatra & Live Bell Banner
          Positioned(
            top: MediaQuery.of(context).padding.top + 68,
            left: AppSpacing.horizontalPadding,
            right: AppSpacing.horizontalPadding,
            child: _buildGlobalWorldBanner(context, sacredTime, webrtc),
          ),

          // Bottom-left Virtual Yatra D-pad + Ring Bell Controls (when active)
          Positioned(
            left: 16,
            bottom: MediaQuery.of(context).padding.bottom + 148,
            child: _buildVirtualYatraControls(sacredTime),
          ),

          // Bottom peek card
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomPeek(crowdRepo, audioService),
          ),

          // Floating action cluster (AR, Buddies, SOS, Layers, etc.)
          Positioned(
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 140,
            child: const FloatingActionCluster(),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalWorldBanner(
    BuildContext context,
    SacredTimeService sacredTime,
    WatchPartyWebRTCService webrtc,
  ) {
    final rcs = RealtimeCommunicationService.to;
    return Obx(() {
      final liveFmt = SacredTimeService.formatMinutes(sacredTime.getCurrentGameMinutes());
      final clockStr = sacredTime.formattedGameTime.value;
      if (liveFmt != clockStr) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          sacredTime.refreshClockSnapshot();
        });
      }
      final praharaLbl = sacredTime.currentPraharaLabel.value;
      final isAarti = sacredTime.aartiLive.value;
      final isParda = sacredTime.pardaClosed.value;
      final isVirtual = controller.isVirtualYatra.value;
      final joinedAudio = webrtc.isJoined.value;
      final micOn = webrtc.isMicOn.value;
      final latestEvt = rcs.latestWorldEvent.value;
      final count3d = rcs.participants.where((p) {
        final ct = p['client_type']?.toString() ?? p['mode']?.toString() ?? '';
        return ct == 'godot_3d' || ct == '3d';
      }).length;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isAarti ? AppColors.templeGold : AppColors.border,
                width: isAarti ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  isAarti ? Icons.local_fire_department : (isParda ? Icons.nights_stay : Icons.schedule),
                  size: 16,
                  color: isAarti ? AppColors.pitambarMustard : AppColors.governmentBlue,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$clockStr · $praharaLbl${isAarti ? ' · AARTI LIVE' : (isParda ? ' · PARDA' : '')}',
                        style: DharmaTypography.caption(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (count3d > 0)
                        Text(
                          '$count3d MayaJagat 3D pilgrim${count3d > 1 ? 's' : ''} nearby',
                          style: DharmaTypography.caption(
                            fontSize: 9,
                            color: AppColors.governmentBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => controller.toggleVirtualYatra(),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isVirtual ? AppColors.governmentBlue : AppColors.blueLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isVirtual ? '3D Walk ON' : 'Walk 3D',
                      style: DharmaTypography.caption(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isVirtual ? Colors.white : AppColors.governmentBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    HapticsService.light();
                    if (joinedAudio) {
                      webrtc.leaveRoom();
                    } else {
                      webrtc.joinRoom(sacredTime.recommendedVoiceRoom(controller.virtualCity.value));
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: joinedAudio ? AppColors.libertyGreen : AppColors.goldLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: joinedAudio ? AppColors.libertyGreen : AppColors.templeGold,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          joinedAudio ? Icons.headset_mic : Icons.volume_up,
                          size: 12,
                          color: joinedAudio ? Colors.white : AppColors.heritageBrown,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          joinedAudio ? 'Live (${webrtc.peers.length + 1})' : 'Audio',
                          style: DharmaTypography.caption(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: joinedAudio ? Colors.white : AppColors.heritageBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (joinedAudio) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () {
                      HapticsService.selection();
                      webrtc.toggleMic();
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: micOn ? AppColors.templeGold : AppColors.neutral200,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        micOn ? Icons.mic : Icons.mic_off,
                        size: 12,
                        color: AppColors.darkestInkBlue,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isVirtual)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: SacredTimeService.cityAnchors.values.map((anchor) {
                    final selected = controller.virtualCity.value == anchor.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => controller.switchVirtualCity(anchor.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.governmentBlue : AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? AppColors.templeGold : AppColors.border,
                            ),
                          ),
                          child: Text(
                            anchor.displayName,
                            style: DharmaTypography.caption(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: selected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          _buildRoleDutyPill(context, sacredTime),
          if (latestEvt != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.darkestInkBlue.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.templeGold.withOpacity(0.7)),
                ),
                child: Text(
                  '🔔 ${latestEvt['actor_name'] ?? 'Pilgrim'}: ${latestEvt['type']?.toString().replaceAll('_', ' ')}',
                  style: DharmaTypography.caption(
                    fontSize: 10,
                    color: AppColors.goldLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildRoleDutyPill(BuildContext context, SacredTimeService sacredTime) {
    final duty = sacredTime.resolveActiveDuty(
      controller.resolvedGameRole(),
      city: controller.virtualCity.value,
    );
    final karmaTotal = sacredTime.karmaPoints.value;
    sacredTime.completedDutyKeys.length;
    final distMeters = controller.distanceMetersToDuty(duty).round();
    final statusBadge = duty.onTime
        ? '2x On-Time'
        : (duty.isPrep ? 'Prep' : duty.windowText);

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        key: const Key('role_duty_guide_pill'),
        onTap: () {
          HapticsService.light();
          _showRoleDutySheet(context, sacredTime);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: duty.isCompleted
                ? AppColors.libertyGreen.withOpacity(0.12)
                : AppColors.goldLight.withOpacity(0.95),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: duty.isCompleted ? AppColors.libertyGreen : AppColors.templeGold,
            ),
          ),
          child: Row(
            children: [
              Icon(
                duty.isCompleted ? Icons.check_circle : Icons.assistant_navigation,
                size: 15,
                color: duty.isCompleted ? AppColors.libertyGreen : AppColors.heritageBrown,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${duty.roleId.replaceAll('_', ' ')} · ${duty.title}',
                      style: DharmaTypography.caption(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkestInkBlue,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${duty.landmarkLabel} · ${distMeters}m · $statusBadge',
                      style: DharmaTypography.caption(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.heritageBrown,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 102),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: duty.isCompleted ? AppColors.libertyGreen : AppColors.governmentBlue,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    duty.isCompleted ? 'Done · $karmaTotal★' : '+${duty.karmaReward} · $karmaTotal★',
                    style: DharmaTypography.caption(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRoleDutySheet(BuildContext context, SacredTimeService sacredTime) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
            child: Obx(() {
              sacredTime.formattedGameTime.value;
              sacredTime.completedDutyKeys.length;
              final duty = sacredTime.resolveActiveDuty(
                controller.resolvedGameRole(),
                city: controller.virtualCity.value,
              );
              final distMeters = controller.distanceMetersToDuty(duty).round();
              final submitting = controller.isSubmittingDuty.value;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.blueLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            duty.roleId.replaceAll('_', ' '),
                            style: DharmaTypography.caption(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.governmentBlue,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: duty.onTime ? AppColors.pitambarMustard : AppColors.goldLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          duty.onTime
                              ? '2x On-Time'
                              : (duty.isPrep ? 'Off-Peak Prep' : 'Active Window'),
                          style: DharmaTypography.caption(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkestInkBlue,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${sacredTime.karmaPoints.value} Karma',
                        style: DharmaTypography.caption(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.heritageBrown,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    duty.title,
                    style: DharmaTypography.subtitle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkestInkBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Target: ${duty.landmarkLabel} · ${distMeters}m · Window ${duty.windowText}',
                    style: DharmaTypography.caption(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.heritageBrown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Reward: +${duty.karmaReward} Karma${duty.coinsReward > 0 ? ' · +${duty.coinsReward} Coins' : ''}',
                    style: DharmaTypography.caption(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.governmentBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < duty.steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: duty.isCompleted ? AppColors.libertyGreen : AppColors.goldLight,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: duty.isCompleted ? AppColors.libertyGreen : AppColors.templeGold,
                              ),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: DharmaTypography.caption(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: duty.isCompleted ? Colors.white : AppColors.darkestInkBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              duty.steps[i],
                              style: DharmaTypography.body(
                                fontSize: 12,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('role_duty_focus_map_btn'),
                          onPressed: () {
                            controller.focusMapOnActiveDuty();
                            Navigator.of(sheetCtx).pop();
                          },
                          icon: const Icon(Icons.my_location, size: 16),
                          label: const Text('Focus Map'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const Key('role_duty_complete_btn'),
                          onPressed: (duty.isCompleted || submitting)
                              ? null
                              : () async {
                                  await controller.completeActiveDuty();
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.governmentBlue,
                            foregroundColor: Colors.white,
                          ),
                          icon: Icon(
                            duty.isCompleted ? Icons.check_circle : Icons.verified,
                            size: 16,
                          ),
                          label: Text(duty.isCompleted ? 'Completed' : 'Complete Duty'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildVirtualYatraControls(SacredTimeService sacredTime) {
    return Obx(() {
      if (!controller.isVirtualYatra.value) return const SizedBox.shrink();
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.templeGold),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.keyboard_arrow_up, size: 22, color: AppColors.governmentBlue),
              onPressed: () => controller.stepVirtualYatra(4.0, 0.0),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.keyboard_arrow_left, size: 22, color: AppColors.governmentBlue),
                  onPressed: () => controller.stepVirtualYatra(0.0, -4.0),
                ),
                InkWell(
                  onTap: () => controller.ringVirtualTempleBell(),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.templeGold,
                    ),
                    child: const Icon(Icons.notifications_active, size: 16, color: AppColors.darkestInkBlue),
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.keyboard_arrow_right, size: 22, color: AppColors.governmentBlue),
                  onPressed: () => controller.stepVirtualYatra(0.0, 4.0),
                ),
              ],
            ),
            IconButton(
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.keyboard_arrow_down, size: 22, color: AppColors.governmentBlue),
              onPressed: () => controller.stepVirtualYatra(-4.0, 0.0),
            ),
          ],
        ),
      );
    });
  }

  void _showPilgrimBottomSheet(
    BuildContext context,
    Map<String, dynamic> buddy,
    String name,
    bool is3d,
    WatchPartyWebRTCService webrtc,
    SacredTimeService sacredTime,
  ) {
    final uid = buddy['user_id']?.toString() ?? '';
    final role = buddy['role']?.toString() ?? 'DEVOTEE';
    final city = buddy['city']?.toString() ?? 'Vrindavan';
    final anim = buddy['anim_state']?.toString() ?? 'idle';
    final voiceRoom = buddy['voice_room']?.toString();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: is3d ? AppColors.governmentBlue : AppColors.libertyGreen,
                  child: Text(is3d ? '3D' : '2D', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: DharmaTypography.h3(fontSize: 16, color: AppColors.textPrimary)),
                      Text(
                        '${role.toTitleCase()} · $city · ${anim.toTitleCase()}',
                        style: DharmaTypography.caption(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.governmentBlue),
                    onPressed: () {
                      controller.greetPilgrim(uid, name);
                      Get.back();
                      Get.snackbar('Radhe Radhe', 'Greeting sent to $name!');
                    },
                    icon: const Icon(Icons.volunteer_activism, size: 16, color: Colors.white),
                    label: const Text('Say Radhe Radhe', style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final targetRoom = (voiceRoom != null && voiceRoom.isNotEmpty)
                          ? voiceRoom
                          : sacredTime.recommendedVoiceRoom(city);
                      webrtc.joinRoom(targetRoom);
                      Get.back();
                    },
                    icon: const Icon(Icons.headset_mic, size: 16, color: AppColors.governmentBlue),
                    label: const Text('Join Voice', style: TextStyle(color: AppColors.governmentBlue)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onMarkerTap(Map<String, dynamic> temple) {
    final uid = temple['uid']?.toString() ?? temple['id']?.toString() ?? '';
    InstitutionPreviewSheet.show(temple, templeUid: uid);
  }

  Marker _buildSelfMarker(LatLng point, {bool isPrivacy = false, bool isLastSeen = false}) {
    final dotColor = isLastSeen ? AppColors.textTertiary : AppColors.governmentBlue;
    final label = isPrivacy ? 'privacy_mode'.tr : (isLastSeen ? 'last_seen'.tr : null);
    final width = label != null ? 90.0 : 44.0;
    final height = label != null ? 70.0 : 44.0;
    return Marker(
      point: point,
      width: width,
      height: height,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: dotColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label.toTitleCase(),
                style: DharmaTypography.caption(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (label != null) const SizedBox(height: 4),
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: dotColor, width: 2.5),
            ),
            child: Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomPeek(CrowdReportRepository crowdRepo, AmbientAudioService audioService) {
    String displayLevel(String level) {
      if (level.toLowerCase().contains('low')) return 'crowd_level_low'.tr;
      if (level.toLowerCase().contains('mod')) return 'crowd_level_mod'.tr;
      if (level.toLowerCase().contains('high')) return 'crowd_level_high'.tr;
      return level;
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.horizontalPadding,
        16,
        AppSpacing.horizontalPadding,
        MediaQuery.of(Get.context!).padding.bottom + 100,
      ),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.97),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.heritageBrown.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(() {
            if (controller.temples.isEmpty) return const SizedBox.shrink();
            final temple = controller.temples.first;
            final templeName = (temple['name']?.toString() ?? '').toTitleCase();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.templeGold.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.temple_hindu, size: 18, color: AppColors.templeGold),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            DharmaSacredTerm.mandir(
                              layout: DharmaSacredTermLayout.inline,
                              fontSize: 11,
                              primaryColor: AppColors.templeGold,
                              secondaryColor: AppColors.heritageBrownLight,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                templeName,
                                style: DharmaTypography.h3(
                                  fontSize: 15,
                                  color: AppColors.heritageBrown,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Flexible(
                              child: DharmaSacredTerm.darshana(
                                layout: DharmaSacredTermLayout.inline,
                                fontSize: 11,
                                primaryColor: AppColors.libertyGreen,
                                secondaryColor: AppColors.heritageBrownLight,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'darshan_open'.tr,
                                style: DharmaTypography.caption(
                                  fontSize: 11,
                                  color: AppColors.libertyGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    DharmaSacredTerm.aarti(
                      layout: DharmaSacredTermLayout.inline,
                      fontSize: 13,
                      primaryColor: AppColors.success,
                      secondaryColor: AppColors.success.withOpacity(0.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Obx(() {
                if (controller.temples.isEmpty) return const SizedBox.shrink();
                final nearestTempleUid = controller.temples.first['uid']?.toString() ?? '';
                return FutureBuilder<Map<String, dynamic>>(
                  future: crowdRepo.getDensity(nearestTempleUid),
                  builder: (_, snapshot) {
                    final level = snapshot.data?['level']?.toString() ?? 'Moderate';
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.searchBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.people, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            displayLevel(level).toTitleCase(),
                            style: DharmaTypography.caption(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  HapticsService.light();
                  audioService.togglePlayback();
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.searchBg,
                    shape: BoxShape.circle,
                  ),
                  child: Obx(() => Icon(
                    audioService.isPlaying.value ? Icons.volume_up : Icons.volume_off,
                    color: AppColors.governmentBlue,
                    size: 22,
                  )),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Obx(() {
            final isPrivacy = controller.isPrivacyMode.value;
            final isGpsOff = controller.isGpsOff.value;
            int activeIndex;
            Color activeSegmentColor;
            if (isGpsOff) {
              activeIndex = 2;
              activeSegmentColor = const Color(0xFFC62828);
            } else if (isPrivacy) {
              activeIndex = 0;
              activeSegmentColor = AppColors.governmentBlue;
            } else {
              activeIndex = 1;
              activeSegmentColor = const Color(0xFF198754);
            }
            return Center(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.searchBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border.withOpacity(0.5)),
                ),
                child: Stack(
                  children: [
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      alignment: Alignment(-1.0 + activeIndex * 1.0, 0),
                      child: Container(
                        width: (MediaQuery.of(Get.context!).size.width - 40 - 48) / 3,
                        height: 40,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: activeSegmentColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        _buildSegment(
                          icon: Icons.masks_outlined,
                          active: activeIndex == 0,
                          activeColor: activeSegmentColor,
                          onTap: () {
                            HapticsService.selection();
                            controller.togglePrivacyMode();
                          },
                        ),
                        _buildSegment(
                          icon: Icons.gps_fixed,
                          active: activeIndex == 1,
                          activeColor: activeSegmentColor,
                          onTap: () {
                            HapticsService.selection();
                            if (isGpsOff) controller.toggleGps();
                            if (isPrivacy) controller.togglePrivacyMode();
                          },
                        ),
                        _buildSegment(
                          icon: Icons.gps_off,
                          active: activeIndex == 2,
                          activeColor: activeSegmentColor,
                          onTap: () {
                            HapticsService.selection();
                            if (!isGpsOff) controller.toggleGps();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSegment({
    required IconData icon,
    required bool active,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Icon(icon, size: 22, color: active ? activeColor : AppColors.textTertiary),
          ),
        ),
      ),
    );
  }
}
