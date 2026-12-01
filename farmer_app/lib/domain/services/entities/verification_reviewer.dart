class VerificationReviewer {
  final String id;
  final String userId;
  final String role; // Admin, Expert, OrganizationRep
  final List<String> specializedCategories;

  const VerificationReviewer({
    required this.id,
    required this.userId,
    required this.role,
    this.specializedCategories = const [],
  });
}
