import '../services/donation_aggregate_service.dart';

class OrganizationDonationAdapter {
  final DonationAggregateService _service;

  OrganizationDonationAdapter(this._service);

  Future<List<Map<String, dynamic>>> getActiveCampaigns(String orgId) async {
    // In real implementation, filter by orgId
    final allCampaigns = await _service.getFeaturedCauses();
    return allCampaigns.where((c) => c.organizationId == orgId).map((c) => {
      'id': c.id,
      'title': c.title,
      'impact_goal': '${c.targetAmount ~/ 100} lives',
      'progress': c.currentAmount / c.targetAmount,
    }).toList();
  }

  Future<Map<String, dynamic>> getImpactSummary(String orgId) async {
    return {
      'total_meals': 15000,
      'students_supported': 45,
      'recent_milestone': 'New School Wing Funded',
    };
  }
}
