import '../../models/pilgrimage/pilgrimage_route.dart';
import '../../models/pilgrimage/pilgrimage_checkpoint.dart';

abstract class IPilgrimageRouteRepository {
  Future<List<PilgrimageRoute>> getAllRoutes();
  Future<PilgrimageRoute?> getRoute(String routeId);
  Future<List<PilgrimageCheckpoint>> getRouteCheckpoints(String routeId);
  Future<void> createCustomRoute(PilgrimageRoute route);
}
