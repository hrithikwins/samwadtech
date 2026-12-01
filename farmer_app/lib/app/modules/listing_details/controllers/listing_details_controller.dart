import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/adapters/organization_donation_adapter.dart';
import '../../../data/models/learning/learning_models.dart';
import '../../../data/models/organization_hub_models.dart';
import '../../../data/services/donation_aggregate_service.dart';
import '../../../data/services/learning_aggregate_service.dart';
import '../../../data/services/organization_aggregate_service.dart';

enum OrganizationRelationshipType { member, volunteer, donor }

enum ListingMembershipStatus { inactive, pending, active }

class ListingDetailsController extends GetxController {
  late final OrganizationDonationAdapter _donationAdapter;
  late final LearningAggregateService _learningService;

  final hubData = Rxn<OrganizationHubData>();
  final learningSummary = Rxn<OrganizationLearningSummary>();
  final selectedRole = OrganizationRelationshipType.member.obs;
  final isLoading = false.obs;
  final isFollowing = false.obs;
  final membershipStatus = ListingMembershipStatus.inactive.obs;
  final activeCampaigns = <Map<String, dynamic>>[].obs;
  final impactSummary = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    final donationService = Get.isRegistered<DonationAggregateService>()
        ? Get.find<DonationAggregateService>()
        : Get.put(DonationAggregateService(), permanent: true);
    _learningService = Get.isRegistered<LearningAggregateService>()
        ? Get.find<LearningAggregateService>()
        : Get.put(LearningAggregateService(), permanent: true);
    _donationAdapter = OrganizationDonationAdapter(donationService);
    fetchHubData(Get.arguments?.toString() ?? 'kashi-vishwanath');
  }

  Future<void> fetchHubData(String id) async {
    isLoading.value = true;
    try {
      final orgService = Get.isRegistered<OrganizationAggregateService>()
          ? Get.find<OrganizationAggregateService>()
          : Get.put(OrganizationAggregateService(), permanent: true);
      hubData.value = await orgService.getOrganizationHubData(id);
      activeCampaigns.value = await _donationAdapter.getActiveCampaigns(id);
      impactSummary.value = await _donationAdapter.getImpactSummary(id);
      learningSummary.value = await _learningService.getOrganizationLearningSummary(id);
    } catch (e) {
      debugPrint('Error fetching live organization hub data: $e');
      hubData.value = OrganizationHubData(
        id: id,
        name: _titleFor(id),
        description: 'Dharmic community organization and service hub.',
        tradition: 'Sanatana Dharma',
        location: 'Bharat',
        memberCount: 0,
        volunteerCount: 0,
        members: const [],
        volunteers: const [],
        activities: const [],
        events: const [],
        volunteerOpportunities: const [],
        learningPrograms: const [],
        pilgrimages: const [],
        teachers: const [],
        contributions: const [],
      );
    } finally {
      isLoading.value = false;
    }
  }

  void toggleFollow() {
    isFollowing.toggle();
  }

  void joinOrganization() {
    membershipStatus.value = ListingMembershipStatus.pending;
    Get.snackbar('Request Sent', 'Membership request submitted.');
  }

  String _titleFor(String id) {
    return id
        .split(RegExp(r'[-_]'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
