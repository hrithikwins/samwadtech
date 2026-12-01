import 'package:get/get.dart';
import 'package:dharma_kendra/domain/pilgrimage/interfaces/pilgrimage_engine.dart';
import 'package:dharma_kendra/domain/pilgrimage/entities/temple_visit.dart';

class PilgrimageController extends GetxController {
  final PilgrimageEngine _engine = Get.find<PilgrimageEngine>();

  final isLoading = false.obs;
  final hubData = Rxn<PilgrimageHubData>();
  final selectedRouteData = Rxn<RouteExplorerData>();

  @override
  void onInit() {
    super.onInit();
    loadHubData();
  }

  Future<void> loadHubData() async {
    isLoading.value = true;
    try {
      const userId = 'current-user-uuid';
      hubData.value = await _engine.getPilgrimageHubData(userId);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load Pilgrimage Hub');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadRouteDetails(String routeId) async {
    isLoading.value = true;
    try {
      const userId = 'current-user-uuid';
      selectedRouteData.value = await _engine.getRouteExplorerData(userId, routeId);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load Route details');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logVisit(String templeUid, {String? notes, String? photoUrl}) async {
    try {
      final visit = TempleVisit(
        visitId: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'current-user-uuid',
        templeUid: templeUid,
        timestamp: DateTime.now(),
        notes: notes,
        metadata: photoUrl != null ? {'photoUrl': photoUrl} : {},
      );
      await _engine.logTempleVisit(visit);
      Get.snackbar('Success', 'Temple visit recorded!');
      await loadHubData();
      if (selectedRouteData.value != null) {
        await loadRouteDetails(selectedRouteData.value!.route.routeId);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to log visit');
    }
  }

  bool isTempleVisited(String templeUid) {
    return hubData.value?.recentVisits.any((v) => v.templeUid == templeUid) ?? false;
  }

  int getVisitCount(String templeUid) {
    return hubData.value?.recentVisits.where((v) => v.templeUid == templeUid).length ?? 0;
  }
}
