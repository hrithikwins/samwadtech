import '../models/organization_models.dart';

abstract class IOrganizationRelationshipRepository {
  Future<List<OrganizationRelationship>> getUserRelationships(String userId);
  Future<List<OrganizationRelationship>> getOrganizationRelationships(String orgId);
  Future<bool> createRelationship(OrganizationRelationship relationship);
  Future<bool> updateRelationshipStatus(String userId, String orgId, MembershipStatus status);
}
