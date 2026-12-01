import '../../models/donations/impact.dart';

abstract class IImpactRepository {
  Future<List<DonationImpact>> getImpactByCampaign(String campaignId);
  Future<List<DonationImpact>> getImpactByOrganization(String organizationId);
  Future<void> reportImpact(DonationImpact impact);
  Future<List<ImpactReport>> getImpactReports(String campaignId);
  Future<void> saveImpactReport(ImpactReport report);
}
