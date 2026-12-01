class DiscoveryFoundation {
  final String category;
  final String language;
  final String? location;
  final String? tradition;
  final String? expertise;
  final String? organizationAffiliation;
  final double minimumRating;
  final bool requiresVerification;

  const DiscoveryFoundation({
    required this.category,
    required this.language,
    this.location,
    this.tradition,
    this.expertise,
    this.organizationAffiliation,
    this.minimumRating = 0.0,
    this.requiresVerification = false,
  });
}
