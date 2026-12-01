import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:dharma_kendra/app/core/constants/dharma_roles.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/utils/haptics_service.dart';
import 'package:dharma_kendra/app/data/services/aarti_sequencing_service.dart';
import 'package:dharma_kendra/app/data/services/ambient_audio_service.dart';
import 'package:dharma_kendra/app/data/services/database_service.dart';
import 'package:dharma_kendra/app/data/services/sacred_time_service.dart';
import 'package:dharma_kendra/app/data/services/realtime_communication_service.dart';
import 'package:dharma_kendra/app/data/services/watch_party_webrtc_service.dart';
import 'package:dharma_kendra/app/modules/sacred/controllers/sacred_controller.dart';
import 'package:dharma_kendra/app/modules/sacred/views/sacred_view.dart';
import 'e2e/e2e_test_helper.dart';

void main() {
  setUpAll(() {
    E2ETestHelper.setupE2ETestEnvironment();
  });

  setUp(() {
    DharmaTypography.isTestMode = true;
    E2ETestHelper.resetE2ETestEnvironment();
    Get.testMode = true;
  });

  tearDown(() {
    E2ETestHelper.resetE2ETestEnvironment();
    DharmaTypography.isTestMode = false;
  });

  group('DharmaRoles game mapping', () {
    test('maps between mobile DB roles and 10 game roles cleanly', () {
      expect(DharmaRoles.toGameRole('PANDIT'), 'PANDIT');
      expect(DharmaRoles.toGameRole('PUJARI'), 'PANDIT');
      expect(DharmaRoles.toGameRole('VOLUNTEER'), 'SEVA_VOLUNTEER');
      expect(DharmaRoles.toGameRole('PILGRIM'), 'DEVOTEE');
      expect(DharmaRoles.toGameRole('SEEKER'), 'DEVOTEE');
      expect(DharmaRoles.toGameRole('STUDENT'), 'LOCAL_GUIDE');
      expect(DharmaRoles.toGameRole('ASTROLOGER'), 'ASTROLOGER');

      expect(DharmaRoles.fromGameRole('PANDIT'), 'PANDIT');
      expect(DharmaRoles.fromGameRole('SEVA_VOLUNTEER'), 'VOLUNTEER');
      expect(DharmaRoles.fromGameRole('DEVOTEE'), 'PILGRIM');
      expect(DharmaRoles.fromGameRole('LOCAL_GUIDE'), 'TEACHER');
    });
  });

  group('SacredTimeService 1.0x Global UTC Clock & Coordinates', () {
    test('computes deterministic 1.0x UTC time and 16 Praharas', () async {
      expect(SacredTimeService.timeScale, 1.0);
      expect(SacredTimeService.computeGameSecondsFromUtc(0), 0);
      expect(SacredTimeService.computeGameSecondsFromUtc(14400000), 14400);
      expect(SacredTimeService.computeGameSecondsFromUtc(86400000), 0);
      // Explicit 24.0x override scale verification
      expect(SacredTimeService.computeGameSecondsFromUtc(60000, scale: 24.0), 1440);
      expect(SacredTimeService.computeGameSecondsFromUtc(900000, scale: 24.0), 21600);
      expect(SacredTimeService.computeGameSecondsFromUtc(3600000, scale: 24.0), 0);

      expect(SacredTimeService.praharaForMinutes(250).id, 'mangala_aarti');
      expect(SacredTimeService.praharaForMinutes(840).pardaClosed, isTrue);
      expect(SacredTimeService.praharaForMinutes(1125).aartiLive, isTrue);
      expect(SacredTimeService.praharaForMinutes(60).id, 'ratri_vishram');

      // Verify exact MayaJagat 3D city anchor coordinates across all 4 cities
      expect(SacredTimeService.anchorForCity('vrindavan').lat, closeTo(27.579978, 1e-6));
      expect(SacredTimeService.anchorForCity('vrindavan').lon, closeTo(77.6905025, 1e-6));
      expect(SacredTimeService.anchorForCity('ayodhya').lat, closeTo(26.7922, 1e-5));
      expect(SacredTimeService.anchorForCity('ayodhya').lon, closeTo(82.1998, 1e-5));
      expect(SacredTimeService.anchorForCity('ujjain').lat, closeTo(23.1765, 1e-5));
      expect(SacredTimeService.anchorForCity('ujjain').lon, closeTo(75.7885, 1e-5));

      // Verify midnight-wrapping ratri_vishram Prahara produces positive countdown
      final svc = Get.put(SacredTimeService());
      svc.setTestTimeOverride(1380); // 23:00 (inside 21:45 - 03:30 ratri_vishram)
      final state = await svc.getSacredState('vrindavan');
      expect(svc.currentPraharaId.value, 'ratri_vishram');
      expect(state.state, SacredState.resting);
      expect(state.timeRemaining.inMinutes, greaterThan(0));
    });

    test('projects 3D meters <-> GPS Lat/Lon accurately for all 4 sacred cities', () {
      for (final city in ['vrindavan', 'varanasi', 'ayodhya', 'ujjain']) {
        final ll = SacredTimeService.local3dToLatLon(city, 42.5, -18.0);
        final back = SacredTimeService.latLonToLocal3d(city, ll.lat, ll.lon);
        expect(back.x, closeTo(42.5, 0.05));
        expect(back.z, closeTo(-18.0, 0.05));
      }
    });

    test('applies server ritual state and selects dynamic Keshi Ghat voice room at Sandhya Aarti', () {
      final svc = Get.put(SacredTimeService());
      svc.setTestTimeOverride(1125); // 18:45 Sandhya Aarti
      svc.activeCity.value = 'vrindavan';
      expect(svc.recommendedVoiceRoom(), 'DK-VRINDAVAN-KESHI');
      svc.applyRitualState({'parda_closed': true, 'aarti_live': false, 'human_pandit_active': true});
      expect(svc.pardaClosed.value, isTrue);
      expect(svc.humanPanditActive.value, isTrue);
      svc.refreshClockSnapshot();
      expect(svc.pardaClosed.value, isTrue, reason: 'Server Parda override survives clock snapshot refresh in same prahara');

      svc.setTestTimeOverride(null);
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      svc.applyServerClockPayload({
        'utc_unix_ms': nowMs,
        'epoch_offset_ms': 0,
        'time_scale': 24.0,
        'game_seconds': 245 * 60,
      });
      expect(svc.getCurrentGameMinutes(), 245, reason: 'Server game_seconds override aligns epoch offset cleanly');
    });

    test('resolves all 10 roles x 4 cities duties and idempotent 2x/prep Karma rewards', () {
      final svc = Get.put(SacredTimeService());
      const allRoles = [
        'PANDIT',
        'DEVOTEE',
        'TILAK_SEVAK',
        'E_RICKSHAW_DRIVER',
        'LOCAL_GUIDE',
        'SWEETS_SELLER',
        'SEVA_VOLUNTEER',
        'ASTROLOGER',
        'GUESTHOUSE_MANAGER',
        'TOURIST',
      ];
      for (final city in ['vrindavan', 'varanasi', 'ayodhya', 'ujjain']) {
        for (final role in allRoles) {
          final active = svc.resolveActiveDuty(role, gameMinutesOverride: 250, city: city);
          expect(active.cityId, city);
          expect(active.roleId, role);
          expect(active.steps.length, 3);
          expect(active.landmarkId, isNotEmpty);
          final roundTrip = SacredTimeService.latLonToLocal3d(city, active.targetLat, active.targetLon);
          expect(roundTrip.x, closeTo(active.targetX, 0.25));
          expect(roundTrip.z, closeTo(active.targetZ, 0.25));

          final offPeak = svc.resolveActiveDuty(role, gameMinutesOverride: 100, city: city);
          expect(offPeak.isPrep, isTrue);
          expect(offPeak.dutyId.startsWith('prep_'), isTrue);
          expect(offPeak.karmaReward, 25);
          expect(offPeak.multiplier, 1);
        }
      }

      svc.setTestTimeOverride(245); // Inside DEVOTEE mangala_darshan (230..300)
      final devoteeDuty = svc.resolveActiveDuty('DEVOTEE', city: 'vrindavan');
      expect(devoteeDuty.dutyId, 'mangala_darshan');
      expect(devoteeDuty.onTime, isTrue);
      expect(devoteeDuty.multiplier, 2);
      expect(devoteeDuty.karmaReward, 100);

      final first = svc.awardDutyCompletion(city: 'vrindavan', role: 'DEVOTEE', duty: devoteeDuty);
      expect(first.awarded, isTrue);
      expect(first.karmaDelta, 100);
      expect(svc.karmaPoints.value, 100);

      final duplicate = svc.awardDutyCompletion(city: 'vrindavan', role: 'DEVOTEE', duty: devoteeDuty);
      expect(duplicate.awarded, isFalse);
      expect(duplicate.karmaDelta, 0);
      expect(svc.karmaPoints.value, 100);
    });
  });

  group('RealtimeCommunicationService & WatchPartyWebRTCService integration', () {
    test('registers all default topics even when channels were requested before connect()', () {
      final rcs = Get.put(RealtimeCommunicationService());

      // Pre-connect channel registrations (WatchParty / Virtual City switch)
      rcs.joinWatchPartyChannel('DK-VRINDAVAN-BIHARI', {'role': 'DEVOTEE'});
      rcs.switchWorldCity('varanasi');
      rcs.currentNavIndex.value = 1;
      rcs.currentRoute.value = '/sangha';

      final topics = rcs.syncDefaultTopicsOnConnect('42');
      expect(topics, contains('watch_party:DK-VRINDAVAN-BIHARI'));
      expect(topics, contains('discover:map'));
      expect(topics, contains('discover:buddies'));
      expect(topics, contains('position:lobby'));
      expect(topics, contains('world:clock'));
      expect(topics, contains('world:varanasi'));
      expect(topics, contains('chat:lobby'));
      expect(topics, contains('learning:lobby'));
      expect(topics, contains('dharma_buddies:index'));
      expect(topics, contains('learning_hub:index'));
      expect(topics, contains('sangha_view:index'));
      expect(topics, contains('dharma_chat:42'));
      expect(topics, contains('user:42'));
      expect(rcs.topicJoinPayloadsForTest['sangha_view:index']?['nav_index'], 1);
      expect(rcs.topicJoinPayloadsForTest['learning_hub:index']?['route'], '/sangha');
      expect(rcs.topicJoinPayloadsForTest['watch_party:DK-VRINDAVAN-BIHARI']?['role'], 'DEVOTEE');

      // User switch cleanup removes old private user topics while keeping watch party
      final topics2 = rcs.syncDefaultTopicsOnConnect('99');
      expect(topics2, isNot(contains('user:42')));
      expect(topics2, isNot(contains('dharma_chat:42')));
      expect(topics2, contains('user:99'));
      expect(topics2, contains('watch_party:DK-VRINDAVAN-BIHARI'));
    });

    test('routes world clock, 3D participant locations, removals, world events, and check-ins', () {
      final sacredTime = Get.put(SacredTimeService());
      final rcs = Get.put(RealtimeCommunicationService());

      rcs.handleMessageForTest('world:vrindavan', 'ritual_state_sync', {
        'clock': {'time_scale': 24.0, 'utc_unix_ms': 900000, 'epoch_offset_ms': 0},
        'city_state': {'parda_closed': false, 'aarti_live': true, 'human_pandit_active': true},
      });
      expect(sacredTime.aartiLive.value, isTrue);
      expect(sacredTime.humanPanditActive.value, isTrue);

      rcs.syncDefaultTopicsOnConnect('1');
      rcs.handleWorldMessageForTest('world:vrindavan', 'ritual_state_changed', {
        'city': 'vrindavan',
        'city_state': {'parda_closed': false, 'aarti_live': true, 'human_pandit_active': true},
        'last_checkin': {'user_id': 'other_99', 'role': 'PANDIT', 'duty_id': 'shringar_aarti', 'karma_awarded': 100},
      });
      expect(sacredTime.karmaPoints.value, 0);

      rcs.handleWorldMessageForTest('world:vrindavan', 'ritual_state_changed', {
        'city': 'vrindavan',
        'city_state': {'parda_closed': false, 'aarti_live': true, 'human_pandit_active': true},
        'last_checkin': {'user_id': '1', 'role': 'PANDIT', 'duty_id': 'mangala_aarti', 'karma_awarded': 120},
      });
      expect(rcs.lastDutyCheckin.value?['duty_id'], 'mangala_aarti');
      expect(sacredTime.karmaPoints.value, 120);
      expect(sacredTime.completedDutyKeys, contains('vrindavan:PANDIT:mangala_aarti'));

      rcs.handleMessageForTest('position:lobby', 'sync_locations', {
        'locations': [
          {
            'user_id': 'godot_p1',
            'name': 'Acharya Ram',
            'client_type': 'godot_3d',
            'mode': '3d',
            'role': 'PANDIT',
            'lat': 27.5798,
            'lon': 77.6901,
            'alt': 1.2,
            'is_speaking': true,
          }
        ]
      });
      expect(rcs.participants.length, 1);
      expect(rcs.participants.first['client_type'], 'godot_3d');
      expect(rcs.participants.first['is_speaking'], isTrue);

      // Integer user_id in location_updated must not throw String? cast TypeError
      rcs.handleMessageForTest('position:lobby', 'location_updated', {
        'user_id': 42,
        'name': 'Gopal Mobile',
        'lat': 27.5799,
        'lon': 77.6905,
      });
      expect(rcs.participants.length, 2);

      rcs.handleMessageForTest('position:lobby', 'location_removed', {'user_id': 'godot_p1'});
      expect(rcs.participants.length, 1);
      rcs.handleMessageForTest('position:lobby', 'location_removed', {'user_id': 42});
      expect(rcs.participants, isEmpty);

      rcs.handleMessageForTest('world:vrindavan', 'world_event_triggered', {
        'event_id': 'bell-1',
        'type': 'temple_bell',
        'actor_name': 'Radhika',
      });
      expect(rcs.latestWorldEvent.value?['type'], 'temple_bell');
    });

    test('enforces deterministic WebRTC initiator and peer media/voice activity state', () async {
      expect(WatchPartyWebRTCService.shouldInitiate('z_user', 'a_user'), isTrue);
      expect(WatchPartyWebRTCService.shouldInitiate('a_user', 'z_user'), isFalse);

      final rcs = Get.put(RealtimeCommunicationService());
      final rtc = Get.put(WatchPartyWebRTCService());
      await rtc.joinRoom('DK-VRINDAVAN-BIHARI');
      expect(rtc.isJoined.value, isTrue);

      // Simulate socket becoming connected after joining room offline
      rcs.socketConnected.value = true;
      expect(rtc.activeRoomCode.value, 'DK-VRINDAVAN-BIHARI');

      await rtc.handleSignalForTest({
        'topic': 'watch_party:DK-VRINDAVAN-BIHARI',
        'event': 'webrtc_peer_join',
        'payload': {
          'user_id': '3d_pandit_1',
          'name': 'Pandit Krishna',
          'clientType': 'godot_3d',
          'role': 'PANDIT',
          'isMicOn': true,
        },
      });
      expect(rtc.peers.containsKey('3d_pandit_1'), isTrue);
      expect(rtc.peers['3d_pandit_1']?['clientType'], 'godot_3d');

      await rtc.handleSignalForTest({
        'topic': 'watch_party:DK-VRINDAVAN-BIHARI',
        'event': 'webrtc_voice_activity',
        'payload': {
          'user_id': '3d_pandit_1',
          'isSpeaking': true,
          'audioLevel': 0.88,
        },
      });
      expect(rtc.peers['3d_pandit_1']?['isSpeaking'], isTrue);
      expect(rtc.peers['3d_pandit_1']?['audioLevel'], 0.88);

      await rtc.handleSignalForTest({
        'topic': 'watch_party:DK-VRINDAVAN-BIHARI',
        'event': 'webrtc_peer_leave',
        'payload': {'user_id': '3d_pandit_1'},
      });
      expect(rtc.peers.containsKey('3d_pandit_1'), isFalse);
    });
  });

  group('SacredController Virtual Yatra & Role Duty Guide UI', () {
    test('fixes cos(lat) map-tap yaw, walk->idle transition, and is_virtual=false exit broadcast', () async {
      Get.put(DatabaseService());
      Get.put(AartiSequencingService());
      final sacredTime = Get.put(SacredTimeService());
      final rcs = Get.put(RealtimeCommunicationService());
      Get.put(WatchPartyWebRTCService());
      final ctrl = Get.put(SacredController());

      ctrl.toggleVirtualYatra('vrindavan');
      expect(ctrl.isVirtualYatra.value, isTrue);
      expect(rcs.outgoingLocationLog.last['is_virtual'], isTrue);
      expect(rcs.outgoingLocationLog.last['anim_state'], 'idle');

      // Moving purely East 40m + North 40m at ~27.58 deg lat must produce ~pi/4 yaw (cos(lat) scaled)
      final start = ctrl.virtualLatLng.value!;
      final nePoint = SacredTimeService.local3dToLatLon('vrindavan', 40.0, -40.0);
      expect(nePoint.lat, greaterThan(start.latitude));
      expect(nePoint.lon, greaterThan(start.longitude));

      ctrl.onMapTap(LatLng(nePoint.lat, nePoint.lon));
      expect(ctrl.virtualYaw.value, closeTo(math.pi / 4, 0.02));
      expect(rcs.outgoingLocationLog.last['anim_state'], 'walk');
      expect(rcs.outgoingLocationLog.last['is_virtual'], isTrue);

      // Wait for 900ms idle debounce to emit anim_state='idle'
      await Future.delayed(const Duration(milliseconds: 1050));
      expect(rcs.outgoingLocationLog.last['anim_state'], 'idle');
      expect(rcs.outgoingLocationLog.last['is_virtual'], isTrue);

      // Toggle OFF must emit is_virtual=false and cancel pending walk->idle timers
      ctrl.stepVirtualYatra(10.0, 0.0);
      expect(rcs.outgoingLocationLog.last['anim_state'], 'walk');
      ctrl.toggleVirtualYatra();
      expect(ctrl.isVirtualYatra.value, isFalse);
      expect(rcs.outgoingLocationLog.last['is_virtual'], isFalse);
      expect(rcs.outgoingLocationLog.last['anim_state'], 'idle');

      // Duty completion via controller awards Karma once and updates activeRoleDuty
      sacredTime.setTestTimeOverride(245);
      expect(sacredTime.activeRoleDuty.value?.dutyId, 'mangala_darshan');
      final res = await ctrl.completeActiveDuty();
      expect(res.awarded, isTrue);
      expect(res.karmaDelta, 100);
      expect(sacredTime.activeRoleDuty.value?.isCompleted, isTrue);
      final resDup = await ctrl.completeActiveDuty();
      expect(resDup.awarded, isFalse);

      // Privacy mode suppresses location broadcasts on Virtual Yatra exit
      final logLenBefore = rcs.outgoingLocationLog.length;
      ctrl.isPrivacyMode.value = true;
      ctrl.toggleVirtualYatra('varanasi'); // turns ON
      ctrl.toggleVirtualYatra(); // turns OFF
      expect(rcs.outgoingLocationLog.length, logLenBefore);
      ctrl.isPrivacyMode.value = false;
    });

    testWidgets('renders Role Duty Guide Pill and expandable Duty Sheet at 320px width with zero overflow', (tester) async {
      Get.put(DatabaseService());
      Get.put(AmbientAudioService());
      Get.put(AartiSequencingService());
      final sacredTime = Get.put(SacredTimeService());
      sacredTime.setTestTimeOverride(245); // Mangala Darshan window (DEVOTEE -> mangala_darshan, 100 Karma)
      Get.put(RealtimeCommunicationService());
      Get.put(WatchPartyWebRTCService());
      Get.put(SacredController());

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(320, 720),
          child: const SacredView(),
        ),
      );
      await tester.pump();

      final pill = find.byKey(const Key('role_duty_guide_pill'));
      expect(pill, findsOneWidget);
      expect(find.textContaining('DEVOTEE'), findsWidgets);

      await tester.tap(pill);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('role_duty_focus_map_btn')), findsOneWidget);
      expect(find.byKey(const Key('role_duty_complete_btn')), findsOneWidget);
      expect(find.textContaining('Reach Mangala Aarti'), findsWidgets);

      await tester.tap(find.byKey(const Key('role_duty_complete_btn')));
      await tester.pump();

      expect(sacredTime.karmaPoints.value, 100);
      expect(find.text('Completed'), findsOneWidget);
    });
  });

  group('AmbientAudioService & Mobile HapticsService', () {
    test('generates bounded-amplitude RIFF WAV buffers and enforces comfortable volume cap', () {
      final audio = Get.put(AmbientAudioService());
      expect(audio.volume.value, closeTo(0.28, 1e-6));
      audio.setVolume(1.0);
      expect(audio.volume.value, lessThanOrEqualTo(AmbientAudioService.maxComfortableVolume));

      for (final deity in DeitySoundscape.values) {
        final wav = AmbientAudioService.buildAmbientLoopWav(deity);
        expect(wav.length, greaterThan(44));
        expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
        expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      }

      final stepWav = AmbientAudioService.buildFootstepWav();
      final bellWav = AmbientAudioService.buildTempleBellWav();
      final chimeWav = AmbientAudioService.buildDutyChimeWav();
      for (final wav in [stepWav, bellWav, chimeWav]) {
        expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
        final bd = wav.buffer.asByteData();
        int maxAbs = 0;
        for (int off = 44; off + 2 <= wav.length; off += 2) {
          final v = bd.getInt16(off, Endian.little).abs();
          if (v > maxAbs) maxAbs = v;
        }
        // Keep synthesized peak cleanly below 0.45 full-scale so mobile speakers never blast
        expect(maxAbs / 32768.0, lessThan(0.45));
      }

      audio.togglePlayback();
      expect(audio.isPlaying.value, isTrue);
      audio.togglePlayback();
      expect(audio.isPlaying.value, isFalse);
    });

    test('triggers mobile haptics and walking/bell audio cues during Virtual Yatra and Duty Check-in', () async {
      Get.put(DatabaseService());
      final audio = Get.put(AmbientAudioService());
      Get.put(AartiSequencingService());
      final sacredTime = Get.put(SacredTimeService());
      Get.put(RealtimeCommunicationService());
      final ctrl = Get.put(SacredController());
      HapticsService.enabled = true;
      HapticsService.resetTelemetry();

      ctrl.toggleVirtualYatra('vrindavan');
      expect(HapticsService.lastProfile, 'selection');

      ctrl.stepVirtualYatra(4.0, 0.0);
      expect(HapticsService.lastProfile, 'light');
      expect(audio.footstepPlayCount, 1);

      ctrl.ringVirtualTempleBell();
      expect(HapticsService.lastProfile, 'heavy');
      expect(audio.bellPlayCount, 1);

      sacredTime.setTestTimeOverride(245);
      final res = await ctrl.completeActiveDuty();
      expect(res.awarded, isTrue);
      expect(HapticsService.lastProfile, 'celebration');
      expect(HapticsService.triggerCount, greaterThanOrEqualTo(4));
    });
  });
}
