import 'package:flutter_test/flutter_test.dart';
import 'package:dharma_kendra/app/data/services/watch_party_webrtc_service.dart';

void main() {
  group('Sprint 3 — Symmetric Radius Sync & Spatial Voice Dumping', () {
    test('Spatial voice gain matches Godot 1:1 across 5m -> 35m -> 55m + SQUAD bypass', () {
      final g5 = WatchPartyWebRTCService.computeSpatialVoiceGain(5.0);
      final g20 = WatchPartyWebRTCService.computeSpatialVoiceGain(20.0);
      final g35 = WatchPartyWebRTCService.computeSpatialVoiceGain(35.0);
      final g42 = WatchPartyWebRTCService.computeSpatialVoiceGain(42.5);
      final g55 = WatchPartyWebRTCService.computeSpatialVoiceGain(55.0);

      expect(g5, 1.0);
      expect(g20, lessThan(g5));
      expect(g20, greaterThan(g35));
      expect(g42, lessThan(g35));
      expect(g42, greaterThan(0.0));
      expect(g55, 0.0);

      // Squad peer bypasses 50m hard distance dump
      expect(
        WatchPartyWebRTCService.computeSpatialVoiceGain(400.0, isSquadPeer: true),
        1.0,
      );
      // OFF mode mutes even at 1m
      expect(
        WatchPartyWebRTCService.computeSpatialVoiceGain(1.0, mode: 'OFF'),
        0.0,
      );
    });

    test('Symmetric zoom-to-radius and nearby counts match Godot ProximityRadiusService', () {
      final z16 = WatchPartyWebRTCService.zoomToRadiusMeters(27.5806, 16.0);
      expect(z16, greaterThan(520.0));
      expect(z16, lessThan(560.0));

      final counts = WatchPartyWebRTCService.computeNearbyCounts(0.0, 0.0, [
        {'user_id': 'p1', 'mode': '2d', 'client_type': 'flutter_2d', 'x': 12.0, 'z': 0.0},
        {'user_id': 'p2', 'mode': '3d', 'client_type': 'godot_3d', 'x': 40.0, 'z': 0.0},
        {'user_id': 'p3', 'mode': '3d', 'client_type': 'godot_3d', 'x': 95.0, 'z': 0.0},
        {'user_id': 'p4', 'mode': '3d', 'client_type': 'godot_3d', 'x': 350.0, 'z': 0.0},
      ]);

      expect(counts['total'], 3);
      expect(counts['count2d'], 1);
      expect(counts['count3d'], 2);
      expect(counts['countInVoiceRadius'], 2);
    });
  });
}
