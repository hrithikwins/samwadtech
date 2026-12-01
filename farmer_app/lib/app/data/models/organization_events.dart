import 'organization_models.dart';

abstract class OrganizationEvent {
  final String userId;
  final String orgId;
  final DateTime timestamp;

  OrganizationEvent({
    required this.userId,
    required this.orgId,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class OrganizationFollowed extends OrganizationEvent {
  OrganizationFollowed({required super.userId, required super.orgId});
}

class OrganizationJoined extends OrganizationEvent {
  final OrganizationRelationshipType relationshipType;
  final OrganizationRole? role;

  OrganizationJoined({
    required super.userId,
    required super.orgId,
    required this.relationshipType,
    this.role,
  });
}

class OrganizationLeft extends OrganizationEvent {
  OrganizationLeft({required super.userId, required super.orgId});
}

class MembershipApproved extends OrganizationEvent {
  final String approvedBy;

  MembershipApproved({
    required super.userId,
    required super.orgId,
    required this.approvedBy,
  });
}

class MembershipRevoked extends OrganizationEvent {
  final String revokedBy;
  final String reason;

  MembershipRevoked({
    required super.userId,
    required super.orgId,
    required this.revokedBy,
    required this.reason,
  });
}

class OrganizationAchievementAwarded extends OrganizationEvent {
  final String badgeId;
  final String badgeName;

  OrganizationAchievementAwarded({
    required super.userId, // Can be null for system-wide, but required by base. Using system ID.
    required super.orgId,
    required this.badgeId,
    required this.badgeName,
  });
}
