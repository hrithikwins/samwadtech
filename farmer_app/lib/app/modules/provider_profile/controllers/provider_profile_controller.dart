import 'package:get/get.dart';
import '../../../data/models/provider_aggregate.dart';
import '../../../data/services/provider_aggregate_service.dart';

class ProviderProfileController extends GetxController {
  final _aggregateService = ProviderAggregateService.to;

  final provider = Rxn<ProviderAggregate>();
  final isLoading = true.obs;
  final isFollowing = false.obs;

  @override
  void onInit() {
    super.onInit();
    final providerId = Get.arguments as String?;
    if (providerId != null && providerId.isNotEmpty) {
      fetchProviderData(providerId);
    } else {
      isLoading.value = false;
      provider.value = null;
    }
  }

  Future<void> fetchProviderData(String providerId) async {
    isLoading.value = true;
    try {
      provider.value = await _aggregateService.getProviderAggregate(providerId);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load provider profile');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleFollow() {
    isFollowing.toggle();
    Get.snackbar(
      isFollowing.value ? 'Followed' : 'Unfollowed',
      'You are ${isFollowing.value ? 'now' : 'no longer'} following ${provider.value?.name}',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void requestConsultation() {
    Get.snackbar(
      'Request Sent',
      'Your consultation request has been sent to ${provider.value?.name}. They will contact you soon.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
