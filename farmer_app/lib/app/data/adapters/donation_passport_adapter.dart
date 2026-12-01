import '../services/donation_aggregate_service.dart';

class DonationPassportAdapter {
  final DonationAggregateService _service;

  DonationPassportAdapter(this._service);

  Future<Map<String, dynamic>> getGivingSummary(String userId) async {
    final profile = await _service.getUserGivingProfile(userId);

    return {
      'total_seva_value': profile['totalDonated'],
      'causes_count': profile['uniqueCampaignsCount'],
      'recognition_tier': (profile['recognitions'] as List).isNotEmpty
          ? (profile['recognitions'] as List).first.recognitionTier
          : 'Seeker',
    };
  }

  Future<List<Map<String, dynamic>>> getGivingImpact(String userId) async {
    // Convert donations to outcome-based impact summaries
    return [
      {'metric': 'Meals Provided', 'value': 120},
      {'metric': 'Sacred Sites Supported', 'value': 3},
    ];
  }

  Future<List<String>> getGivingMilestones(String userId) async {
    return ['3 Year Supporter', 'Annadanam Patron'];
  }
}
