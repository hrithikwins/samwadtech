class GovernancePolicy {
  final String id;
  final String ownerId; // Organization or Community ID
  final String title;
  final String description;
  final List<GovernanceRule> rules;
  final bool isActive;
  final DateTime createdAt;

  const GovernancePolicy({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.rules,
    this.isActive = true,
    required this.createdAt,
  });
}

class GovernanceRule {
  final String id;
  final String policyId;
  final String name;
  final String definition;
  final Map<String, dynamic> constraints;

  const GovernanceRule({
    required this.id,
    required this.policyId,
    required this.name,
    required this.definition,
    this.constraints = const {},
  });
}

class GovernanceAction {
  final String id;
  final String policyId;
  final String authorityId;
  final String actionType;
  final String targetId;
  final String reason;
  final DateTime executedAt;

  const GovernanceAction({
    required this.id,
    required this.policyId,
    required this.authorityId,
    required this.actionType,
    required this.targetId,
    required this.reason,
    required this.executedAt,
  });
}

class GovernanceAuthority {
  final String id;
  final String entityId; // The ID of the person or role
  final String scope; // Global, Community, Organization
  final List<String> permissions;

  const GovernanceAuthority({
    required this.id,
    required this.entityId,
    required this.scope,
    required this.permissions,
  });
}
