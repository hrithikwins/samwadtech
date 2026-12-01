abstract class ServiceProviderEvent {
  final DateTime occurredAt;
  ServiceProviderEvent() : occurredAt = DateTime.now();
}

class ServiceProfileCreated extends ServiceProviderEvent {
  final String profileId;
  final String userId;
  final String categoryId;

  ServiceProfileCreated({
    required this.profileId,
    required this.userId,
    required this.categoryId,
  });
}

class ProviderVerified extends ServiceProviderEvent {
  final String profileId;
  final String verifierId;
  final String status;

  ProviderVerified({
    required this.profileId,
    required this.verifierId,
    required this.status,
  });
}

class CredentialAdded extends ServiceProviderEvent {
  final String credentialId;
  final String profileId;
  final String type;

  CredentialAdded({
    required this.credentialId,
    required this.profileId,
    required this.type,
  });
}

class ServiceOfferingCreated extends ServiceProviderEvent {
  final String offeringId;
  final String profileId;
  final String title;

  ServiceOfferingCreated({
    required this.offeringId,
    required this.profileId,
    required this.title,
  });
}

class AvailabilityUpdated extends ServiceProviderEvent {
  final String profileId;
  final String mode;

  AvailabilityUpdated({
    required this.profileId,
    required this.mode,
  });
}

class OrganizationAffiliationAdded extends ServiceProviderEvent {
  final String profileId;
  final String organizationId;
  final String relationshipType;

  OrganizationAffiliationAdded({
    required this.profileId,
    required this.organizationId,
    required this.relationshipType,
  });
}
