import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../data/repositories/temple_repository.dart';
import '../../../data/repositories/festival_repository.dart';
import '../../../data/services/aarti_sequencing_service.dart';
import '../../../data/services/ambient_audio_service.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../../data/services/sacred_time_service.dart';
import '../../../data/services/watch_party_webrtc_service.dart';
import '../../../core/constants/dharma_roles.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptics_service.dart';
import '../../auth/controllers/auth_controller.dart';

class SacredController extends GetxController {
  final _repository = TempleRepository();
  final _festivalRepo = FestivalRepository();
  final _sequencer = Get.find<AartiSequencingService>();
  final MapController mapController = MapController();

  final isLoading = false.obs;
  final currentPosition = Rxn<Position>();
  final temples = <Map<String, dynamic>>[].obs;
  final liveRituals = <Map<String, dynamic>>[].obs;
  final activeFestival = Rxn<String>();
  final isPrivacyMode = false.obs;
  final isGpsOff = false.obs;
  final isVirtualYatra = false.obs;
  final virtualCity = 'vrindavan'.obs;
  final virtualLatLng = Rxn<LatLng>();
  final virtualYaw = 0.0.obs;
  final isSubmittingDuty = false.obs;
  bool isMapReady = false;
  LatLng? lastAnchorCenter;
  Position? lastKnownPosition;
  StreamSubscription<Position>? _gpsSubscription;
  Timer? _virtualIdleTimer;
  Timer? _gpsIdleTimer;
  Worker? _authWorker;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<RealtimeCommunicationService>()) {
      final rcsCity = RealtimeCommunicationService.to.activeWorldCity.value.trim().toLowerCase();
      if (rcsCity.isNotEmpty) {
        virtualCity.value = SacredTimeService.anchorForCity(rcsCity).id;
      }
    }
    _syncRoleDutyState();
    if (Get.isRegistered<AuthController>()) {
      _authWorker = ever(Get.find<AuthController>().currentUser, (_) => _syncRoleDutyState());
    }
    ever(currentPosition, (pos) {
      if (pos != null && !isVirtualYatra.value) {
        lastKnownPosition = pos;
        if (isMapReady) {
          mapController.move(LatLng(pos.latitude, pos.longitude), 15.0);
        }
        _broadcastPosition(pos.latitude, pos.longitude, alt: pos.altitude, isVirtual: false);
        _scheduleGpsIdleTransition();
      }
    });
    if (Get.isRegistered<WatchPartyWebRTCService>()) {
      final rtc = WatchPartyWebRTCService.to;
      ever(rtc.isSpeaking, (_) => _rebroadcastVoiceState());
      ever(rtc.isMicOn, (_) => _rebroadcastVoiceState());
    }
    fetchData();
  }

  void _syncRoleDutyState() {
    if (!Get.isRegistered<SacredTimeService>()) return;
    final st = SacredTimeService.to;
    final normCity = SacredTimeService.anchorForCity(virtualCity.value).id;
    st.activeCity.value = normCity;
    st.refreshActiveDuty(resolvedGameRole(), city: normCity);
  }

  void _rebroadcastVoiceState() {
    if (isPrivacyMode.value) return;
    if (isVirtualYatra.value && virtualLatLng.value != null) {
      final v = virtualLatLng.value!;
      _broadcastPosition(v.latitude, v.longitude, isVirtual: true, animState: 'idle');
    } else if (currentPosition.value != null && !isGpsOff.value) {
      final p = currentPosition.value!;
      _broadcastPosition(p.latitude, p.longitude, alt: p.altitude, isVirtual: false, animState: 'idle');
    }
  }

  String resolvedGameRole() {
    try {
      if (Get.isRegistered<AuthController>()) {
        return DharmaRoles.toGameRole(Get.find<AuthController>().currentUser.value?.role);
      }
    } catch (_) {}
    return 'DEVOTEE';
  }

  void _broadcastPosition(
    double lat,
    double lon, {
    double alt = 0.0,
    bool isVirtual = false,
    String animState = 'walk',
    double? yaw,
  }) {
    if (isPrivacyMode.value) return;
    try {
      if (!Get.isRegistered<RealtimeCommunicationService>()) return;
      final rcs = Get.find<RealtimeCommunicationService>();
      final city = virtualCity.value;
      final local3d = SacredTimeService.latLonToLocal3d(city, lat, lon);
      bool micOn = false;
      bool speaking = false;
      double level = 0.0;
      String? voiceRoom;
      if (Get.isRegistered<WatchPartyWebRTCService>()) {
        final rtc = WatchPartyWebRTCService.to;
        micOn = rtc.isMicOn.value;
        speaking = rtc.isSpeaking.value;
        level = rtc.voiceLevel.value;
        voiceRoom = rtc.isJoined.value ? rtc.activeRoomCode.value : null;
      }
      rcs.updateLocation(
        lat,
        lon,
        alt: alt,
        mode: '2d',
        x: local3d.x,
        y: alt,
        z: local3d.z,
        yaw: yaw ?? virtualYaw.value,
        role: resolvedGameRole(),
        city: SacredTimeService.anchorForCity(city).displayName,
        isVirtual: isVirtual,
        animState: animState,
        isMicOn: micOn,
        isSpeaking: speaking,
        voiceLevel: level,
        voiceRoom: voiceRoom,
      );
    } catch (e) {
      debugPrint('Error updating location via websocket: $e');
    }
  }

  void _scheduleVirtualIdleTransition() {
    _virtualIdleTimer?.cancel();
    _virtualIdleTimer = Timer(const Duration(milliseconds: 900), () {
      if (!isVirtualYatra.value) return;
      final pos = virtualLatLng.value;
      if (pos == null) return;
      _broadcastPosition(
        pos.latitude,
        pos.longitude,
        isVirtual: true,
        animState: 'idle',
        yaw: virtualYaw.value,
      );
    });
  }

  void _scheduleGpsIdleTransition() {
    _gpsIdleTimer?.cancel();
    _gpsIdleTimer = Timer(const Duration(milliseconds: 1800), () {
      if (isVirtualYatra.value || isGpsOff.value || isPrivacyMode.value) return;
      final pos = currentPosition.value;
      if (pos == null) return;
      _broadcastPosition(
        pos.latitude,
        pos.longitude,
        alt: pos.altitude,
        isVirtual: false,
        animState: 'idle',
      );
    });
  }

  void toggleVirtualYatra([String? city]) {
    unawaited(HapticsService.selection());
    isVirtualYatra.value = !isVirtualYatra.value;
    if (isVirtualYatra.value) {
      _gpsIdleTimer?.cancel();
      _gpsIdleTimer = null;
      switchVirtualCity(city ?? virtualCity.value);
    } else {
      _virtualIdleTimer?.cancel();
      _virtualIdleTimer = null;
      if (isPrivacyMode.value) return;
      final anchor = SacredTimeService.anchorForCity(virtualCity.value);
      final gpsPos = (!isGpsOff.value) ? currentPosition.value : null;
      final target = gpsPos != null
          ? LatLng(gpsPos.latitude, gpsPos.longitude)
          : (virtualLatLng.value ?? LatLng(anchor.lat, anchor.lon));
      _broadcastPosition(
        target.latitude,
        target.longitude,
        alt: gpsPos?.altitude ?? 0.0,
        isVirtual: false,
        animState: 'idle',
      );
    }
  }

  void switchVirtualCity(String cityKey) {
    unawaited(HapticsService.selection());
    _virtualIdleTimer?.cancel();
    _virtualIdleTimer = null;
    final norm = cityKey.trim().toLowerCase();
    virtualCity.value = SacredTimeService.anchorForCity(norm).id;
    final anchor = SacredTimeService.anchorForCity(virtualCity.value);
    final startPoint = LatLng(anchor.lat, anchor.lon);
    virtualLatLng.value = startPoint;
    if (isMapReady) {
      mapController.move(startPoint, 16.8);
    }
    if (Get.isRegistered<RealtimeCommunicationService>()) {
      RealtimeCommunicationService.to.switchWorldCity(virtualCity.value);
    }
    _syncRoleDutyState();
    _broadcastPosition(anchor.lat, anchor.lon, isVirtual: true, animState: 'idle');
  }

  void onMapTap(LatLng tapLatLng) {
    if (!isVirtualYatra.value) return;
    final anchor = SacredTimeService.anchorForCity(virtualCity.value);
    final cur = virtualLatLng.value ?? LatLng(anchor.lat, anchor.lon);
    final curL3d = SacredTimeService.latLonToLocal3d(virtualCity.value, cur.latitude, cur.longitude);
    final nextL3d = SacredTimeService.latLonToLocal3d(virtualCity.value, tapLatLng.latitude, tapLatLng.longitude);
    final eastMeters = nextL3d.x - curL3d.x;
    final northMeters = -(nextL3d.z - curL3d.z);
    if (eastMeters.abs() > 1e-6 || northMeters.abs() > 1e-6) {
      virtualYaw.value = atan2(eastMeters, northMeters);
    }
    virtualLatLng.value = tapLatLng;
    unawaited(HapticsService.light());
    if (Get.isRegistered<AmbientAudioService>()) {
      Get.find<AmbientAudioService>().playSoftFootstep();
    }
    _broadcastPosition(tapLatLng.latitude, tapLatLng.longitude, isVirtual: true, animState: 'walk', yaw: virtualYaw.value);
    _scheduleVirtualIdleTransition();
  }

  void stepVirtualYatra(double northMeters, double eastMeters) {
    if (!isVirtualYatra.value) isVirtualYatra.value = true;
    final anchor = SacredTimeService.anchorForCity(virtualCity.value);
    final cur = virtualLatLng.value ?? LatLng(anchor.lat, anchor.lon);
    final local = SacredTimeService.latLonToLocal3d(virtualCity.value, cur.latitude, cur.longitude);
    final nextX = local.x + eastMeters;
    final nextZ = local.z - northMeters;
    final nextLl = SacredTimeService.local3dToLatLon(virtualCity.value, nextX, nextZ);
    virtualYaw.value = atan2(eastMeters, northMeters);
    final nextPoint = LatLng(nextLl.lat, nextLl.lon);
    virtualLatLng.value = nextPoint;
    if (isMapReady) {
      mapController.move(nextPoint, mapController.camera.zoom);
    }
    unawaited(HapticsService.light());
    if (Get.isRegistered<AmbientAudioService>()) {
      Get.find<AmbientAudioService>().playSoftFootstep();
    }
    _broadcastPosition(nextPoint.latitude, nextPoint.longitude, isVirtual: true, animState: 'walk', yaw: virtualYaw.value);
    _scheduleVirtualIdleTransition();
  }

  ResolvedRoleDuty? activeDutySnapshot({int? gameMinutesOverride}) {
    if (!Get.isRegistered<SacredTimeService>()) return null;
    return SacredTimeService.to.resolveActiveDuty(
      resolvedGameRole(),
      gameMinutesOverride: gameMinutesOverride,
      city: virtualCity.value,
    );
  }

  double distanceMetersToDuty(ResolvedRoleDuty duty) {
    final anchor = SacredTimeService.anchorForCity(duty.cityId);
    final origin = isVirtualYatra.value && virtualLatLng.value != null
        ? virtualLatLng.value!
        : (currentPosition.value != null && !isGpsOff.value
            ? LatLng(currentPosition.value!.latitude, currentPosition.value!.longitude)
            : LatLng(anchor.lat, anchor.lon));
    const distCalc = Distance();
    return distCalc.as(LengthUnit.Meter, origin, LatLng(duty.targetLat, duty.targetLon));
  }

  void focusMapOnActiveDuty() {
    final duty = activeDutySnapshot();
    if (duty == null) return;
    unawaited(HapticsService.selection());
    final target = LatLng(duty.targetLat, duty.targetLon);
    if (isMapReady) {
      mapController.move(target, 16.5);
    }
  }

  Future<({bool awarded, int karmaDelta, bool syncedRemote})> completeActiveDuty({
    int? gameMinutesOverride,
  }) async {
    final stSvc = Get.isRegistered<SacredTimeService>() ? SacredTimeService.to : null;
    if (stSvc == null || isSubmittingDuty.value) {
      return (awarded: false, karmaDelta: 0, syncedRemote: false);
    }
    isSubmittingDuty.value = true;
    try {
      final role = resolvedGameRole();
      final city = SacredTimeService.anchorForCity(virtualCity.value).id;
      final duty = stSvc.resolveActiveDuty(role, gameMinutesOverride: gameMinutesOverride, city: city);

      int? serverKarma;
      int? serverCoins;
      int? serverTotalXp;
      bool alreadyCompletedServer = false;
      bool syncedRemote = false;

      if (Get.isRegistered<RealtimeCommunicationService>()) {
        final rcs = RealtimeCommunicationService.to;
        if (rcs.socketConnected.value) {
          try {
            final actorName = Get.isRegistered<AuthController>()
                ? (Get.find<AuthController>().currentUser.value?.name ?? 'Pilgrim')
                : 'Pilgrim';
            final resp = await rcs.pushDutyCheckin(
              city: city,
              role: role,
              dutyId: duty.dutyId,
              name: actorName,
              landmarkId: duty.landmarkId,
              x: duty.targetX,
              z: duty.targetZ,
            );
            syncedRemote = resp['accepted'] == true;
            alreadyCompletedServer = resp['already_completed'] == true;
            serverKarma = (resp['karma_awarded'] as num?)?.toInt();
            serverCoins = (resp['coins_awarded'] as num?)?.toInt();
            serverTotalXp = (resp['total_xp'] as num?)?.toInt();
          } catch (e) {
            debugPrint('[SacredController] Remote duty check-in fallback to local: $e');
          }
        }
      }

      final award = stSvc.awardDutyCompletion(
        city: city,
        role: role,
        duty: duty,
        serverKarmaAwarded: serverKarma,
        serverCoinsAwarded: serverCoins,
        alreadyCompletedOnServer: alreadyCompletedServer,
      );

      if (award.awarded) {
        unawaited(HapticsService.celebration());
        if (Get.isRegistered<AmbientAudioService>()) {
          Get.find<AmbientAudioService>().playDutyChime();
        }
      }

      if (award.awarded && Get.isRegistered<AuthController>()) {
        final auth = Get.find<AuthController>();
        final curUser = auth.currentUser.value;
        if (curUser != null) {
          final nextXp = serverTotalXp ?? (curUser.reputationXp + award.karmaDelta);
          auth.currentUser.value = curUser.copyWith(reputationXp: nextXp);
        }
      }

      return (awarded: award.awarded, karmaDelta: award.karmaDelta, syncedRemote: syncedRemote);
    } finally {
      isSubmittingDuty.value = false;
    }
  }

  void ringVirtualTempleBell() {
    unawaited(HapticsService.heavy());
    if (Get.isRegistered<AmbientAudioService>()) {
      Get.find<AmbientAudioService>().playTempleBell();
    }
    if (!Get.isRegistered<RealtimeCommunicationService>()) return;
    final pos = virtualLatLng.value ??
        (currentPosition.value != null
            ? LatLng(currentPosition.value!.latitude, currentPosition.value!.longitude)
            : LatLng(SacredTimeService.anchorForCity(virtualCity.value).lat, SacredTimeService.anchorForCity(virtualCity.value).lon));
    final l3d = SacredTimeService.latLonToLocal3d(virtualCity.value, pos.latitude, pos.longitude);
    final cityKey = virtualCity.value.trim().toLowerCase();
    final landmarkId = switch (cityKey) {
      'varanasi' => 'varanasi_core',
      'ayodhya' => 'ayodhya_core',
      'ujjain' => 'ujjain_core',
      _ => 'bihari',
    };
    RealtimeCommunicationService.to.pushWorldEvent(
      type: 'temple_bell',
      city: virtualCity.value,
      landmarkId: landmarkId,
      x: l3d.x,
      y: 1.5,
      z: l3d.z,
      lat: pos.latitude,
      lon: pos.longitude,
      role: resolvedGameRole(),
    );
  }

  void greetPilgrim(String targetId, String targetName) {
    unawaited(HapticsService.medium());
    if (!Get.isRegistered<RealtimeCommunicationService>()) return;
    RealtimeCommunicationService.to.pushPilgrimInteract(
      city: virtualCity.value,
      targetId: targetId,
      kind: 'radhe_radhe',
      message: 'Radhe Radhe, $targetName! Join darshan together.',
      voiceRoom: Get.isRegistered<SacredTimeService>()
          ? SacredTimeService.to.recommendedVoiceRoom(virtualCity.value)
          : SacredTimeService.anchorForCity(virtualCity.value).defaultVoiceRoom,
    );
  }

  void onMapReady() {
    isMapReady = true;
    final pos = currentPosition.value;
    if (pos != null) {
      mapController.move(LatLng(pos.latitude, pos.longitude), 13.0);
    }
  }

  final RxMap<String, int> nearbyCounts = <String, int>{
    'total': 0,
    'count2d': 0,
    'count3d': 0,
    'countInVoiceRadius': 0,
  }.obs;

  void onPositionChanged(MapCamera position, bool hasGesture) {
    final center = position.center;
    final zoom = position.zoom;
    final radiusMeters = WatchPartyWebRTCService.zoomToRadiusMeters(center.latitude, zoom);
    refreshNearbySpatialSync(center: center, radiusMeters: radiusMeters);

    if (lastAnchorCenter == null) {
      lastAnchorCenter = center;
      _fetchTemplesAt(center);
      return;
    }

    final distance = _calculateDistance(center, lastAnchorCenter!);
    final radiusKm = radiusMeters / 1000.0;

    // If center has moved more than 10% of visible radius
    if (distance > 0.1 * radiusKm) {
      lastAnchorCenter = center;
      _fetchTemplesAt(center);
    }
  }

  void refreshNearbySpatialSync({LatLng? center, double radiusMeters = 200.0}) {
    if (!Get.isRegistered<RealtimeCommunicationService>()) return;
    final rcs = Get.find<RealtimeCommunicationService>();
    final refCenter = center ??
        (isVirtualYatra.value ? virtualLatLng.value : null) ??
        (currentPosition.value != null
            ? LatLng(currentPosition.value!.latitude, currentPosition.value!.longitude)
            : null);
    if (refCenter == null) return;

    final city = virtualCity.value;
    final local3d = SacredTimeService.latLonToLocal3d(city, refCenter.latitude, refCenter.longitude);
    final peers = <Map<String, dynamic>>[];
    final rtc = Get.isRegistered<WatchPartyWebRTCService>() ? WatchPartyWebRTCService.to : null;
    for (final entry in rcs.presenceData.entries) {
      final raw = entry.value;
      if (raw is! Map) continue;
      final lat = (raw['lat'] as num?)?.toDouble();
      final lon = (raw['lon'] as num?)?.toDouble();
      if (lat == null || lon == null) continue;
      final peer3d = SacredTimeService.latLonToLocal3d(city, lat, lon);
      final distM = _calculateDistance(refCenter, LatLng(lat, lon)) * 1000.0;
      peers.add({
        'user_id': entry.key,
        'x': peer3d.x,
        'z': peer3d.z,
        'mode': raw['mode']?.toString() ?? '2d',
        'client_type': raw['client_type']?.toString() ?? '',
      });
      if (rtc != null && rtc.isJoined.value) {
        rtc.updatePeerSpatialAudio(
          entry.key,
          distM,
          isSquadPeer: raw['is_squad_peer'] == true,
        );
      }
    }
    nearbyCounts.assignAll(
      WatchPartyWebRTCService.computeNearbyCounts(
        local3d.x,
        local3d.z,
        peers,
        maxRadiusMeters: radiusMeters,
      ),
    );
  }

  double _calculateDistance(LatLng p1, LatLng p2) {
    const p = 0.017453292519943295; // pi / 180
    final a = 0.5 - cos((p2.latitude - p1.latitude) * p)/2 + 
          cos(p1.latitude * p) * cos(p2.latitude * p) * 
          (1 - cos((p2.longitude - p1.longitude) * p))/2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  Future<void> _fetchTemplesAt(LatLng center) async {
    try {
      final fetchedTemples = await _repository.getAllTemples(
        lat: center.latitude,
        lng: center.longitude,
      );
      temples.value = fetchedTemples;

      if (fetchedTemples.isNotEmpty) {
        final firstTempleUid = fetchedTemples.first['uid']?.toString();
        if (firstTempleUid != null) {
          final festivals = await _festivalRepo.getFestivalOverrides(firstTempleUid);
          if (festivals.isNotEmpty) {
            activeFestival.value = festivals.first['name'];
            liveRituals.value = _sequencer.sequenceAartis(List<Map<String, dynamic>>.from(festivals.first['rituals'] ?? []));
          } else {
            activeFestival.value = null;
            final rawRituals = await _repository.getLiveRituals(firstTempleUid);
            liveRituals.value = _sequencer.sequenceAartis(rawRituals);
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching temples at coordinates: $e');
    }
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    try {
      await determinePosition();
    } catch (e) {
      if (Get.overlayContext != null) {
        Get.snackbar('error'.tr, e.toString());
      } else {
        debugPrint('[SacredController] fetchData failed before overlay mount: $e');
      }
    } finally {
      isLoading.value = false;
    }
  }

  void togglePrivacyMode() {
    isPrivacyMode.toggle();
    try {
      final rcs = Get.find<RealtimeCommunicationService>();
      rcs.updatePrivacy(isPrivacyMode.value);
      if (isPrivacyMode.value) {
        rcs.updateLocation(0, 0);
      } else {
        final pos = currentPosition.value;
        if (pos != null) {
          rcs.updateLocation(pos.latitude, pos.longitude, alt: pos.altitude);
        }
      }
    } catch (_) {}
    if (isPrivacyMode.value) {
      Get.snackbar(
        'privacy_mode'.tr,
        'location_hidden_from_others'.tr,
        backgroundColor: AppColors.governmentBlue,
        colorText: Colors.white,
        borderRadius: 18,
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        'privacy_mode'.tr,
        'location_visible_to_others'.tr,
        backgroundColor: AppColors.governmentBlue,
        colorText: Colors.white,
        borderRadius: 18,
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 2),
      );
    }
  }

  void toggleGps() {
    isGpsOff.toggle();
    try {
      final rcs = Get.find<RealtimeCommunicationService>();
      rcs.updateGps(!isGpsOff.value);
    } catch (_) {}
    if (isGpsOff.value) {
      lastKnownPosition = currentPosition.value;
      _gpsSubscription?.cancel();
      _gpsSubscription = null;
      currentPosition.value = null;
      Get.snackbar(
        'gps_off'.tr,
        'gps_turned_off'.tr,
        backgroundColor: const Color(0xFFC62828),
        colorText: Colors.white,
        borderRadius: 18,
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 2),
      );
    } else {
      determinePosition();
      Get.snackbar(
        'gps_on'.tr,
        'gps_turned_on'.tr,
        backgroundColor: const Color(0xFF198754),
        colorText: Colors.white,
        borderRadius: 18,
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  void onClose() {
    _virtualIdleTimer?.cancel();
    _virtualIdleTimer = null;
    _gpsIdleTimer?.cancel();
    _gpsIdleTimer = null;
    _authWorker?.dispose();
    _authWorker = null;
    _gpsSubscription?.cancel();
    super.onClose();
  }

  Future<void> determinePosition() async {
    if (isGpsOff.value) return;
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final context = Get.context;
      bool consentGiven = true;
      if (context != null) {
        final res = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Temple & Darshan Discovery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            content: const Text(
              'Dharma Kendra accesses your location to center the sacred map on your current kshetra, discover nearby temples and live aartis, and compute local auspicious timings.',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Not Now', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.governmentBlue),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Enable Location', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
        consentGiven = res ?? false;
      }

      if (!consentGiven) return;

      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    final pos = await Geolocator.getCurrentPosition();
    currentPosition.value = pos;

    _gpsSubscription?.cancel();
    _gpsSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      currentPosition.value = position;
    });
  }
}
