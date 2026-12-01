enum OrganizationType {
  temple,
  ashram,
  matha,
  mission,
  trust,
  gurukul,
  community,
  peetham,
}

enum OrganizationRelationshipType {
  follower,
  member,
  volunteer,
  student,
  disciple,
  teacher,
  trustee,
  resident,
  donor,
  organizer,
  administrator,
}

enum MembershipStatus {
  pending,
  active,
  inactive,
  suspended,
  completed,
  revoked,
}

enum OrganizationRole {
  // Temple Roles
  templeAdmin,
  headPriest,
  priest,

  // Gurukul Roles
  acharya,
  teacher,
  student,
  parent,

  // Trust Roles
  trustee,
  manager,

  // General Roles
  volunteer,
  member,
  donor,
  resident,
  organizer,
}

class OrganizationRelationship {
  final String userId;
  final String orgId;
  final OrganizationType orgType;
  final OrganizationRelationshipType relationshipType;
  final OrganizationRole? specificRole;
  final MembershipStatus status;
  final DateTime joinedAt;

  OrganizationRelationship({
    required this.userId,
    required this.orgId,
    required this.orgType,
    required this.relationshipType,
    this.specificRole,
    this.status = MembershipStatus.active,
    DateTime? joinedAt,
  }) : joinedAt = joinedAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'orgId': orgId,
      'orgType': orgType.name,
      'relationshipType': relationshipType.name,
      'specificRole': specificRole?.name,
      'status': status.name,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  factory OrganizationRelationship.fromJson(Map<String, dynamic> json) {
    return OrganizationRelationship(
      userId: json['userId'],
      orgId: json['orgId'],
      orgType: OrganizationType.values.byName(json['orgType']),
      relationshipType: OrganizationRelationshipType.values.byName(json['relationshipType']),
      specificRole: json['specificRole'] != null ? OrganizationRole.values.byName(json['specificRole']) : null,
      status: MembershipStatus.values.byName(json['status']),
      joinedAt: DateTime.parse(json['joinedAt']),
    );
  }
}
