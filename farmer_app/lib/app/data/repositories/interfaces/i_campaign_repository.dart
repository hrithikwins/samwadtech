import '../../models/donations/campaign.dart';

abstract class ICampaignRepository {
  Future<DonationCampaign> getCampaignById(String id);
  Future<List<DonationCampaign>> getActiveCampaigns();
  Future<List<DonationCampaign>> getCampaignsByOrganization(String organizationId);
  Future<void> saveCampaign(DonationCampaign campaign);
  Future<List<CampaignMilestone>> getMilestones(String campaignId);
  Future<CampaignProgress> getProgress(String campaignId);
}
