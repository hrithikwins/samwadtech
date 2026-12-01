import 'package:get/get.dart';

import '../../../data/services/donation_aggregate_service.dart';

import 'package:url_launcher/url_launcher.dart';

class CampaignDetailsController extends GetxController {
  late final DonationAggregateService _donationAggregateService;

  final campaignData = Rxn<Map<String, dynamic>>();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _donationAggregateService = Get.isRegistered<DonationAggregateService>()
        ? Get.find<DonationAggregateService>()
        : Get.put(DonationAggregateService(), permanent: true);
    loadCampaign(Get.arguments?.toString() ?? 'ganga-ghat-maintenance');
  }

  Future<void> loadCampaign(String campaignId) async {
    isLoading.value = true;
    try {
      campaignData.value = await _donationAggregateService.getCampaignData(campaignId);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> initiateDonation() async {
    final campaign = campaignData.value?['campaign'];
    final String targetUrl = (campaign != null && campaign.description != null && campaign.description.contains('http'))
        ? 'https://www.gangaaction.org'
        : 'https://www.gangaaction.org';
    final uri = Uri.parse(targetUrl);

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        Get.snackbar('Official Trust Portal', 'Please visit $targetUrl in your browser to contribute directly.');
      }
    } catch (_) {
      Get.snackbar('Official Trust Portal', 'Please visit $targetUrl in your browser to contribute directly.');
    }
  }
}

