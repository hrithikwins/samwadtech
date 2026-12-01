import 'package:flutter_test/flutter_test.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/pilgrimage_route.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/temple_visit.dart';
import 'package:dharma_kendra/domain/pilgrimage/value_objects/pilgrimage_enums.dart';
import 'package:dharma_kendra/domain/pilgrimage/config/sacred_routes.dart';

void main() {
  group('Pilgrimage Domain Entities', () {
    test('Should create a PilgrimageRoute', () {
      final route = PilgrimageRoute(
        routeId: 'route-1',
        name: 'Test Route',
        routeType: RouteType.circuit,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(route.routeId, 'route-1');
      expect(route.name, 'Test Route');
    });

    test('Should create a TempleVisit', () {
      final visit = TempleVisit(
        visitId: 'visit-1',
        userId: 'user-1',
        templeUid: 'temple-1',
        timestamp: DateTime.now(),
      );

      expect(visit.visitId, 'visit-1');
      expect(visit.verificationStatus, VerificationStatus.pending);
    });
  });

  group('Pilgrimage Configuration', () {
    test('Should have initial sacred routes', () {
      expect(INITIAL_SACRED_ROUTES.isNotEmpty, true);
      expect(INITIAL_SACRED_ROUTES.any((r) => r.name == '12 Jyotirlingas'), true);
    });
  });
}
