import 'dart:math';
import 'package:get/get.dart';
import '../repositories/temple_repository.dart';
import '../models/discovery_engine.dart';

class NearbyService extends GetxService {
  final TempleRepository _templeRepo = TempleRepository();

  Future<List<NearbyEntity>> getNearbyEntities({
    required double latitude,
    required double longitude,
    double radiusKm = 50.0,
    int limit = 20,
  }) async {
    final entities = <NearbyEntity>[];
    try {
      final temples = await _templeRepo.getAllTemples();
      for (final temple in temples) {
        final lat = (temple['lat'] as num?)?.toDouble();
        final lng = (temple['lng'] as num?)?.toDouble();
        if (lat == null || lng == null) continue;

        final distance = _haversine(latitude, longitude, lat, lng);
        if (distance <= radiusKm) {
          entities.add(NearbyEntity(
            entityId: temple['uid']?.toString() ?? '',
            entityType: DiscoveryEntityType.temple,
            distanceInMeters: (distance * 1000).round().toDouble(),
            contextualData: {
              'name': temple['name']?.toString() ?? '',
              'city': temple['city']?.toString() ?? '',
              'state': temple['state']?.toString() ?? '',
              'deity': temple['deity']?.toString() ?? '',
              'lat': lat,
              'lng': lng,
            },
          ));
        }
      }
    } catch (e) {
      // Return empty list if query fails
    }

    entities.sort((a, b) => a.distanceInMeters.compareTo(b.distanceInMeters));
    return entities.take(limit).toList();
  }

  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _toRadians(double degree) => degree * pi / 180;
}
