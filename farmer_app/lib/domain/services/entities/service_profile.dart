class ServiceProfile {
  final String id;
  final String userId;
  final String categoryId;
  final String bio;
  final String status; // active, inactive, etc.
  final List<String> specializations;
  final List<String> credentialIds;
  final List<String> offeringIds;
  final String verificationId;

  const ServiceProfile({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.bio,
    required this.status,
    this.specializations = const [],
    this.credentialIds = const [],
    this.offeringIds = const [],
    required this.verificationId,
  });
}
