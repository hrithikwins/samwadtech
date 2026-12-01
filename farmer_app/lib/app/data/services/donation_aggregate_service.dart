import 'package:get/get.dart';

import '../models/donations/campaign.dart';
import '../models/donations/donation.dart';
import '../repositories/campaign_repository.dart';

class DonationAggregateService extends GetxService {
  final CampaignRepository _campaignRepository = CampaignRepository();

  Future<List<DonationCampaign>> getFeaturedCauses() {
    return _campaignRepository.getActiveCampaigns();
  }

  Future<Map<String, dynamic>> getCampaignData(String campaignId) async {
    final campaign = await _campaignRepository.getCampaignById(campaignId);
    final progress = await _campaignRepository.getProgress(campaignId);

    return {
      'campaign': campaign,
      'progress': progress,
      'impact': <DonationImpactMetric>[
        const DonationImpactMetric(metricName: 'Meals Served', metricValue: 1200),
        const DonationImpactMetric(metricName: 'Families Supported', metricValue: 80),
      ],
      'reports': <DonationImpactReport>[],
    };
  }

  Future<Map<String, dynamic>> getUserGivingProfile(String userId) async {
    final donations = <Donation>[
      Donation(
        id: 'demo-donation',
        donorId: userId,
        organizationId: 'kashi-vishwanath',
        campaignId: 'ganga-ghat-maintenance',
        amount: 2100,
        categoryId: DonationCategory.annadanam,
        timestamp: DateTime.now(),
        status: 'completed',
      ),
    ];

    return {
      'donations': donations,
      'totalDonated': donations.fold<double>(0, (sum, donation) => sum + donation.amount),
      'uniqueCampaignsCount': donations.map((donation) => donation.campaignId).toSet().length,
      'recognitions': [
        DonationRecognition(
          id: 'recognition-demo',
          donationId: donations.first.id,
          donorId: userId,
          recognitionTier: 'Patron',
          recognizedAt: DateTime.now(),
        ),
      ],
    };
  }
}

class DonationImpactMetric {
  final String metricName;
  final double metricValue;

  const DonationImpactMetric({
    required this.metricName,
    required this.metricValue,
  });
}

class DonationImpactReport {
  final String title;
  final String content;

  const DonationImpactReport({
    required this.title,
    required this.content,
  });
}

