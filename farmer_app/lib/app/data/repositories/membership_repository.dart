import '../models/organization_models.dart';

abstract class IMembershipRepository {
  Future<MembershipStatus> getMembershipStatus(String userId, String orgId);
  Future<bool> requestMembership(String userId, String orgId, OrganizationRelationshipType type, {OrganizationRole? role});
  Future<bool> approveMembership(String userId, String orgId, String approvedBy);
  Future<bool> revokeMembership(String userId, String orgId, String revokedBy, String reason);
}

class MembershipRepository implements IMembershipRepository {
  @override
  Future<MembershipStatus> getMembershipStatus(String userId, String orgId) async {
    return MembershipStatus.inactive;
  }

  @override
  Future<bool> requestMembership(String userId, String orgId, OrganizationRelationshipType type, {OrganizationRole? role}) async {
    return true;
  }

  @override
  Future<bool> approveMembership(String userId, String orgId, String approvedBy) async {
    return true;
  }

  @override
  Future<bool> revokeMembership(String userId, String orgId, String revokedBy, String reason) async {
    return true;
  }
}
