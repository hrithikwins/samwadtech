class EventOrganizationRelationship {
  final String eventId;
  final String organizationId;
  final String relationshipType; // HOST, CO_HOST, SPONSOR, PARTNER

  EventOrganizationRelationship({
    required this.eventId,
    required this.organizationId,
    required this.relationshipType,
  });
}
