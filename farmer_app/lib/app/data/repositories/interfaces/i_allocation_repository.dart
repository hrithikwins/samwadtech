import '../../models/donations/transparency.dart';

abstract class IAllocationRepository {
  Future<List<FundAllocation>> getAllocationsByCampaign(String campaignId);
  Future<void> saveAllocation(FundAllocation allocation);
  Future<List<FundUsage>> getUsageByAllocation(String allocationId);
  Future<void> saveUsage(FundUsage usage);
  Future<List<AuditReference>> getAuditReferences(String allocationId);
}
